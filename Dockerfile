FROM localstack/localstack

RUN apt-get update && apt-get install -y --no-install-recommends \
    hugo \
    ca-certificates \
    git \
    golang

WORKDIR /opt/code/localstack

COPY . .

RUN chmod +x ./setup.sh \
    && mkdir -p /etc/localstack/init/ready.d \
    && mv ./setup.sh /etc/localstack/init/ready.d/init-aws.sh

EXPOSE 4566
