## Overview

This README will be a TLDR version of the [first HabibiOps blog post](https://habibiops.com/p/static-site-deployment-on-s3-using-containerized-localstack/).

## Build the Image

The command below is used to build the container:
```shell
podman build . -t localstack-gohugo
```

## Run the Container

The command below is used to run the container from the root directory:
```shell
podman run -it -p 4566:4566 --name localstack-gohugo localstack-gohugo
```

## Access the Site

The URL can be found in `hugo-mixedpaper/hugo.toml`:
```shell
baseURL = 'https://testwebsite.s3-website.localhost.localstack.cloud:4566'
```
Paste the URL in the browser and done.
