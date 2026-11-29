
import os
import io
import json
import logging
from urllib.parse import unquote_plus

import boto3
from PIL import (
    Image,
    ImageOps,
    UnidentifiedImageError,
    ImageFile,
)

# --------------------------------------------------
# Configuration
# --------------------------------------------------

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")

UPLOAD_BUCKET = os.environ["UPLOAD_BUCKET_NAME"]
PROCESSED_BUCKET = os.environ["PROCESSED_BUCKET_NAME"]

MAX_IMAGE_SIZE_MB = int(os.environ.get("MAX_IMAGE_SIZE_MB", "10"))
MAX_IMAGE_DIMENSION = int(os.environ.get("MAX_IMAGE_DIMENSION", "4096"))

JPEG_QUALITY = int(os.environ.get("JPEG_QUALITY", "85"))
LOW_QUALITY_JPEG_QUALITY = int(
    os.environ.get("LOW_QUALITY_JPEG_QUALITY", "60")
)
THUMBNAIL_SIZE = int(os.environ.get("THUMBNAIL_SIZE", "300"))

# Reject truncated images rather than silently processing partial data.
ImageFile.LOAD_TRUNCATED_IMAGES = False

# --------------------------------------------------
# Image Validation
# --------------------------------------------------

def validate_image(image):
    """Validate image format and dimensions."""

    supported_formats = {"JPEG", "PNG", "WEBP"}

    if image.format not in supported_formats:
        raise ValueError(
            f"Unsupported image format: {image.format}"
        )

    width, height = image.size

    if width <= 0 or height <= 0:
        raise ValueError("Invalid image dimensions")

    return True


# --------------------------------------------------
# Image Resizing
# --------------------------------------------------

def resize_image(image):
    """Resize image while preserving its aspect ratio."""

    image = ImageOps.exif_transpose(image)

    if max(image.size) > MAX_IMAGE_DIMENSION:
        image.thumbnail(
            (MAX_IMAGE_DIMENSION, MAX_IMAGE_DIMENSION),
            Image.Resampling.LANCZOS
        )

    return image


# --------------------------------------------------
# Image Format Conversion
# --------------------------------------------------

def convert_to_rgb(image):
    """Convert image to RGB and preserve transparency on white."""

    if image.mode in ("RGBA", "LA", "PA"):
        image = image.convert("RGBA")

        background = Image.new(
            "RGB",
            image.size,
            (255, 255, 255)
        )

        background.paste(
            image,
            mask=image.getchannel("A")
        )

        return background

    if image.mode == "P":
        image = image.convert("RGBA")

        background = Image.new(
            "RGB",
            image.size,
            (255, 255, 255)
        )

        background.paste(
            image,
            mask=image.getchannel("A")
        )

        return background

    return image.convert("RGB")


# --------------------------------------------------
# Generate Image Variants
# --------------------------------------------------

def create_image_variants(image):
    """Generate five optimized image variants."""

    variants = {}

    jpeg_image = convert_to_rgb(image)

    # Compressed JPEG
    buffer = io.BytesIO()

    jpeg_image.save(
        buffer,
        format="JPEG",
        quality=JPEG_QUALITY,
        optimize=True
    )

    variants["compressed.jpg"] = (
        "image/jpeg",
        buffer.getvalue()
    )

    # Low-quality JPEG
    buffer = io.BytesIO()

    jpeg_image.save(
        buffer,
        format="JPEG",
        quality=LOW_QUALITY_JPEG_QUALITY,
        optimize=True
    )

    variants["low-quality.jpg"] = (
        "image/jpeg",
        buffer.getvalue()
    )

    # PNG
    buffer = io.BytesIO()

    image.save(
        buffer,
        format="PNG",
        optimize=True
    )

    variants["image.png"] = (
        "image/png",
        buffer.getvalue()
    )

    # Thumbnail
    thumbnail = image.copy()

    thumbnail.thumbnail(
        (THUMBNAIL_SIZE, THUMBNAIL_SIZE),
        Image.Resampling.LANCZOS
    )

    buffer = io.BytesIO()

    thumbnail.save(
        buffer,
        format="PNG",
        optimize=True
    )

    variants["thumbnail.png"] = (
        "image/png",
        buffer.getvalue()
    )

    # WEBP
    buffer = io.BytesIO()

    jpeg_image.save(
        buffer,
        format="WEBP",
        quality=JPEG_QUALITY
    )

    variants["image.webp"] = (
        "image/webp",
        buffer.getvalue()
    )

    return variants


# --------------------------------------------------
# Upload Processed Images
# --------------------------------------------------

def upload_variants(original_key, variants):
    """Upload generated variants to the processed bucket."""

    base_key = original_key.rsplit(".", 1)[0]

    uploaded_files = []

    for filename, (content_type, image_data) in variants.items():

        output_key = f"{base_key}/{filename}"

        s3.put_object(
            Bucket=PROCESSED_BUCKET,
            Key=output_key,
            Body=image_data,
            ContentType=content_type
        )

        uploaded_files.append(output_key)

        logger.info(
            "Uploaded processed image: s3://%s/%s",
            PROCESSED_BUCKET,
            output_key
        )

    return uploaded_files


# --------------------------------------------------
# Process Image
# --------------------------------------------------

def process_image(bucket, key, version_id=None):
    """Download, validate, process and upload an image."""

    logger.info(
        "Processing image: s3://%s/%s",
        bucket,
        key
    )

    request = {
        "Bucket": bucket,
        "Key": key
    }

    if version_id:
        request["VersionId"] = version_id

    response = s3.get_object(**request)

    file_size = response["ContentLength"]
    size_mb = file_size / (1024 * 1024)

    if size_mb > MAX_IMAGE_SIZE_MB:
        logger.warning(
            "LARGE_IMAGE: Image size %.2f MB exceeds threshold of %s MB",
            size_mb,
            MAX_IMAGE_SIZE_MB
        )

    image_data = response["Body"].read()

    try:
        with Image.open(io.BytesIO(image_data)) as source_image:

            validate_image(source_image)

            source_image.load()

            image = source_image.copy()

    except (
        UnidentifiedImageError,
        Image.DecompressionBombError,
        OSError,
        ValueError
    ) as error:

        logger.error(
            "ERROR: Invalid or unsupported image %s: %s",
            key,
            error
        )

        raise ValueError(
            f"Invalid or unsupported image: {key}"
        ) from error

    image = resize_image(image)

    logger.info(
        "Image dimensions after resizing: %s x %s",
        image.width,
        image.height
    )

    variants = create_image_variants(image)

    uploaded_files = upload_variants(
        key,
        variants
    )

    logger.info(
        "Successfully processed %s. Generated %s variants.",
        key,
        len(uploaded_files)
    )

    return uploaded_files


# --------------------------------------------------
# Lambda Handler
# --------------------------------------------------

def lambda_handler(event, context):
    """Process images uploaded to the source S3 bucket."""

    logger.info(
        "Received S3 event: %s",
        json.dumps(event)
    )

    processed_count = 0

    for record in event.get("Records", []):

        if record.get("eventSource") != "aws:s3":
            continue

        bucket = record["s3"]["bucket"]["name"]

        key = unquote_plus(
            record["s3"]["object"]["key"]
        )

        version_id = record["s3"]["object"].get("versionId")

        if bucket != UPLOAD_BUCKET:
            logger.warning(
                "Ignoring event from unexpected bucket: %s",
                bucket
            )
            continue

        process_image(
            bucket,
            key,
            version_id
        )

        processed_count += 1

    return {
        "statusCode": 200,
        "body": json.dumps({
            "message": "Image processing completed",
            "processed_count": processed_count
        })
    }
