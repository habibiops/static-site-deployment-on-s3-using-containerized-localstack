#!/bin/bash

set -euo pipefail

readonly BASE_DIR="/opt/code/localstack"
readonly SITE_DIR="$BASE_DIR/hugo-mixedpaper"
readonly PUBLIC_DIR="$SITE_DIR/public"
readonly BUCKET="testwebsite"
readonly POLICY_FILE="bucket_policy.json"

awslocal s3 mb "s3://$BUCKET"
awslocal s3api put-bucket-policy --bucket "$BUCKET" --policy "file://$POLICY_FILE"

# delete the previous build
rm -rf $PUBLIC_DIR

# build the site
cd "$SITE_DIR" && hugo --gc --minify

# deploy to S3
cd "$PUBLIC_DIR" || exit
awslocal s3 sync . "s3://$BUCKET" --delete

# set the index page and error document
awslocal s3 website "s3://$BUCKET/" --index-document index.html --error-document 404.html
