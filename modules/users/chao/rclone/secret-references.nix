{
  rcloneIcloudAppleId = {
    variable = "RCLONE_CONFIG_ICLOUD_APPLE_ID";
    reference = "op://Development/Rclone/icloud drive/apple id";
  };
  rcloneIcloudPassword = {
    variable = "RCLONE_CONFIG_ICLOUD_PASSWORD";
    reference = "op://Development/Rclone/icloud drive/password";
  };
  rcloneR2AccessKeyId = {
    variable = "RCLONE_CONFIG_R2_ACCESS_KEY_ID";
    reference = "op://Development/Rclone/s3/access key id";
  };
  rcloneR2SecretAccessKey = {
    variable = "RCLONE_CONFIG_R2_SECRET_ACCESS_KEY";
    reference = "op://Development/Rclone/s3/secret access key";
  };
  rcloneR2Endpoint = {
    variable = "RCLONE_CONFIG_R2_ENDPOINT";
    reference = "op://Development/Rclone/s3/endpoint";
  };
}
