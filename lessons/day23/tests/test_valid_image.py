
import io
import os
import unittest
from unittest.mock import patch

from PIL import Image

os.environ["UPLOAD_BUCKET_NAME"] = "test-upload-bucket"
os.environ["PROCESSED_BUCKET_NAME"] = "test-processed-bucket"

from lambda_function import process_image


class TestValidImage(unittest.TestCase):

    @patch("lambda_function.s3.put_object")
    @patch("lambda_function.s3.get_object")
    def test_valid_image_generates_five_variants(
        self,
        mock_get_object,
        mock_put_object
    ):
        image_buffer = io.BytesIO()

        Image.new("RGB", (800, 600), color="blue").save(
            image_buffer,
            format="JPEG"
        )

        image_data = image_buffer.getvalue()

        mock_get_object.return_value = {
            "ContentLength": len(image_data),
            "Body": io.BytesIO(image_data)
        }

        uploaded_files = process_image(
            "test-upload-bucket",
            "sample.jpg"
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
