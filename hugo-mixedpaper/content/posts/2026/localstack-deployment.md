+++
date = '2025-12-28T11:12:16Z'
draft = false
title = 'Localstack Deployment'
mermaid = true
+++

# Localstack Deployment

## Overview

Previously, Hugo was setup locally in a docker container and tested on the browser, allowing to experiment smoothly with
various templates. However, the production environment is different, as the static-site is to be eventually hosted on
S3.

The goal is to setup the local environment as closely as possible to the production one. For that, **Localstack** will
be utilized. The updated setup is now as follows:

- A new container is created that will contain:
    - Localstack
    - Hugo setup
- Configuring an S3 bucket to host the static-site
- Configure Hugo to deploy directly to the S3 bucket

## Localstack Container

Localstack already has its own container available and is configured with all the needed tools to utilize the APIs.
However, the container doesn't have any hugo-related dependencies. Therefore, a new container will be created **from**
the Localstack and adjusting it to fit our needs.

The `Dockerfile` below:

```dockerfile
FROM localstack/localstack

RUN apt update -y && \
    apt install -y \
    hugo \
    git \
    nano && \
    rm -rf /var/cache/apt/*

ENTRYPOINT ["/bin/bash"]
```

Build the image:

```shell
podman build . -t localstack-gohugo
```

Then run the container using the command:

```bash
podman run \                       
  -it \         
  -p 127.0.0.1:4566:4566 \
  -p 127.0.0.1:4510-4559:4510-4559 \
  -v ./hugo-mixedpaper:/opt/code/loocalstack/hugo-mixedpaper  
  --name localstack-gohugo localstack-gohugo
```

> When using Docker, the parameter `-v /var/run/docker.sock:/var/run/docker.sock` has to be set.

The container will run in the foreground, as the `localstack start` command is running, similar to a webserver. To
access the container, simply open another terminal and use the command:

```shell
podman exec -it localstack-gohugo bash
```

## S3 Bucket Setup

The following main tasks are needed to setup the bucket:

- Bucket creation
- Applying bucket policy

Bucket creation is fairly straightforward and can be done using the command below:

```shsell
awslocal s3 mb s3://testwebsite
```

Afterwards, a policy has to be set on the bucket so that accessing the website is possible. Since the aim of the website
is to be publicly visible, anyone with an internet connection should be able to access and view the content. Therefore,
the following bucket policy will be set:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::testwebsite/*"
    }
  ]
}

```

The policy above simply has an `Allow` effect for all (`*`) users (`Principal`) performing the `Action` of getting an
object, hence `s3:GetObject`. Lastly, this policy has to apply to the actual bucket resource,`testwebsite`.

Finally, the policy is applied to the bucket by using the following command:

```shell
awslocal s3api put-bucket-policy --bucket testwebsite --policy file://bucket_policy.json
```

## Deploying to S3

Below is a brief requirement list for performing the deployment:

- Setup the `hugo.toml` configuration file
- Build the static site
- Deploy the site to S3

### hugo.toml Configuration File

> The `hugo.toml` config file is already properly set when building the image, however, this section explains how to set
> the configuration file.

The configuration file is fairly straight forward, only four parameters need to be set and, most importantly, the
`baseURL` as it should point to the S3 bucket. On the Localstack, the S3 bucket takes several formats, most common one
is the virtual hosted-style: `http://<BUCKET_NAME>.s3-website.localhost.localstack.cloud:4566`. Hence, the configuration
file looks as follows

```toml
baseURL = 'https://testwebsite.s3-website.localhost.localstack.cloud:4566'
languageCode = 'en-us'
title = 'My Hugo Site'
theme = 'mixedpaper'
```

> It's possible to set a section for `deployments`, however, it doesn't seem to be well integrated with `localstack`. So
> this will be skippede for the time being.

> The virtual hosted-style URL might cause issues when trying to access from the browser. On MacOS, this only works in
> Safari, other browsers fail to resolve. The alternative is to use path-style instead, setting
`baseURL = 'http://localhost:4566/<s3-bucket-name>/index.html'`

### Building the Site

A single command is needed to build site:

```shell
hugo
```

That's all what's needed, as `hugo` would proceed to build the actual site and content, generating a `public` folder.
The `public` folder holds all of the relevant static files such as HTML, CSS, static images etc.

Once the site has been built and all the content's generated, the index page can be set using the command:

```shell
#inside of the generated public directory
awslocal s3 website s3://testwebsite/ --index-document index.html
```

### Deploying to S3

Deploying to S3 means to simply upload the `public` directory to S3. This can be achieved using the `s3 sync` command as
follows:

```shell
awslocal s3 sync ./ s3://testwebsite
```

The site is now hosted onto the S3 bucket `testwebsite`. To test that, simply open the browser and paste the base
URL: [https://testwebsite.s3-website.localhost.localstack.cloud:4566](https://testwebsite.s3-website.localhost.localstack.cloud:4566).

## Further Automation

To reduce the setup, a helper script was implemented and the `Dockerfile` is adjusted as follows:

```dockerfile
FROM localstack/localstack

RUN apt update -y && \
    apt install -y  \
    hugo  &&  \
    rm -rf /var/cache/apt/*

WORKDIR /opt/code/localstack

# copy S3 bucket policy
COPY ./bucket_policy.json ./

# copy the shell script
COPY ./setup.sh ./

# set the shell script to executable
RUN chmod +x ./setup.sh

# set to the same entrypoint of the original localstack container, otherwise it will fail to run
ENTRYPOINT ["docker-entrypoint.sh"]
```

The changes are as follow:

- Add the existing site for quick testing
- Copy the bucket policy json file
- Copy the script and adjust the mode to executable

The rest of the work from creating the bucket to deployment will be handled by the script:

```bash
#!/bin/bash

# define variables
BASE_DIR="/opt/code/localstack"
SITE_DIR="$BASE_DIR/hugo-mixedpaper"
BUCKET="testwebsite"
POLICY_FILE="bucket_policy.json"

# setup the bucket
awslocal s3 mb s3://$BUCKET
awslocal s3api put-bucket-policy --bucket $BUCKET --policy file://$POLICY_FILE

# build the site
cd $SITE_DIR && hugo

# deploy to S3
cd "$SITE_DIR/public" && awslocal s3 sync . s3://$BUCKET

# set the index page
awslocal s3 website s3://testwebsite/ --index-document index.html
```

Since the script is copied into the container, the only thing left to do is to simply enter the container and execute it
as such:

```bash
podman exec -it localstack-gohugo
./setup.sh
```

Then simply access the site from the browser at the
URL: [https://testwebsite.s3-website.localhost.localstack.cloud:4566](https://testwebsite.s3-website.localhost.localstack.cloud:4566)

## Conclusion

The setup explored in this post so far is mainly for local development and minimizing the manual work as much as
possible. In short, we've managed to:

- Extend Localstack image to integrate Hugo and other dependencies.
- Implement a script to automate the setup inside of Docker, performing:
    - S3 creation and configuration.
    - Buildling and deploying the site to local S3

For the time being, this might suffice. However, as the proejct moves forward, other options might be explored and be
more feasible. One such approach is:

- Setting up a CI/CD that will build the site and sync with the S3
- Setting up a **dev** and **prod** buckets with a pipeline for each

A final note for this post, the built image is fairly big for what it really is. The localstack public image on its own,
once pulled, is 1.22GB in size. Adding the additional dependencies resulted to a total of 1.8GB.

## References

1. [Localstack Docker Installation](https://docs.localstack.cloud/aws/getting-started/installation/#docker)
2. [Localstack Docker Image](https://hub.docker.com/r/localstack/localstack)
3. [Localstack Dockerfile](https://github.com/localstack/localstack/blob/main/Dockerfile)
4. [Localstack S3 Static Site](https://docs.localstack.cloud/aws/tutorials/s3-static-website-terraform/)