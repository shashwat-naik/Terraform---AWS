
import io
import os
import unittest
from unittest.mock import patch

os.environ["UPLOAD_BUCKET_NAME"] = "test-upload-bucket"
os.environ["PROCESSED_BUCKET_NAME"] = "test-processed-bucket"

from lambda_function import process_image


class TestInvalidImage(unittest.TestCase):

    @patch("lambda_function.s3.get_object")
    def test_invalid_image_is_rejected(self, mock_get_object):

        mock_get_object.return_value = {
            "ContentLength": 25,
            "Body": io.BytesIO(b"This is not a valid image")
        }

        with self.assertRaises(ValueError):
            process_image(
                "test-upload-bucket",
                "invalid-file.jpg"
            )


if __name__ == "__main__":
    unittest.main()
