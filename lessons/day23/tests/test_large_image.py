
import io
import os
import unittest
from unittest.mock import patch

from PIL import Image

os.environ["UPLOAD_BUCKET_NAME"] = "test-upload-bucket"
os.environ["PROCESSED_BUCKET_NAME"] = "test-processed-bucket"

from lambda_function import process_image


class TestLargeImage(unittest.TestCase):

    @patch("lambda_function.MAX_IMAGE_SIZE_MB", 1)
    @patch("lambda_function.s3.put_object")
    @patch("lambda_function.s3.get_object")
    def test_large_image_generates_warning_and_is_processed(
        self,
        mock_get_object,
        mock_put_object
    ):
        image_buffer = io.BytesIO()

        Image.effect_noise((1600, 1600), 100).convert("RGB").save(
            image_buffer,
            format="PNG"
        )

        image_data = image_buffer.getvalue()

        self.assertGreater(len(image_data), 1024 * 1024)

        mock_get_object.return_value = {
            "ContentLength": len(image_data),
            "Body": io.BytesIO(image_data)
        }

        with self.assertLogs("root", level="WARNING") as logs:
            uploaded_files = process_image(
                "test-upload-bucket",
                "large-image.png"
            )

        self.assertTrue(
            any("LARGE_IMAGE" in log for log in logs.output)
        )

        self.assertEqual(len(uploaded_files), 5)
        self.assertEqual(mock_put_object.call_count, 5)

        for call in mock_put_object.call_args_list:
            self.assertEqual(
                call.kwargs["Bucket"],
                "test-processed-bucket"
            )


if __name__ == "__main__":
    unittest.main()
