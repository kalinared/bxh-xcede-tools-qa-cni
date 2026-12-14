# Creates docker container that runs bxh-xcede-tools fmriqa algorithms
#
#

# Start with neurodebian image
FROM --platform=linux/amd64 neurodebian:xenial
MAINTAINER Flywheel <support@flywheel.io>

# Add non-free sources
RUN echo deb http://neurodeb.pirsquared.org data main contrib non-free >> /etc/apt/sources.list.d/neurodebian.sources.list
RUN echo deb http://neurodeb.pirsquared.org xenial main contrib non-free >> /etc/apt/sources.list.d/neurodebian.sources.list

# Install packages
# debhelper is pinned to the Ubuntu version: the NeuroDebian backport (12.x) has
# unmet deps on xenial, which breaks lsb-core -> alien -> debhelper
RUN apt-get update \
    && apt-get install -y \
    lsb-core \
    bsdtar \
    zip \
    unzip \
    gzip \
    curl \
    jq \
    python-pip \
    afni \
    debhelper=9.20160115ubuntu3

# Download/install bhx-xcede tools
ENV VERSION=bxh_xcede_tools-1.11.14-lsb30.x86_64
# NITRC blocks scripted downloads (bot check), so download this file in a browser
# and place it next to this Dockerfile before building:
#   https://www.nitrc.org/frs/download.php/10144/bxh_xcede_tools-1.11.14-lsb30.x86_64.tgz
# ADD auto-extracts a local .tgz into /opt/
ADD ${VERSION}.tgz /opt/
ENV PATH=$PATH:/opt/${VERSION}/bin

# Download/Install webpage2html
ENV COMMIT=4dec20eba862335aaf1718d04b313bdc96e7dc8e
ENV URL=https://github.com/zTrix/webpage2html/archive/$COMMIT.zip
RUN curl -#L  $URL | bsdtar -xf- -C /opt/
WORKDIR /opt
RUN mv webpage2html-$COMMIT webpage2html
# Install webpage2html deps from apt: pip 8 on Python 2 pulls versions that no longer support py2
RUN apt-get install -y python-bs4 python-lxml python-requests python-termcolor

RUN mkdir /usr/share/fonts/default && ln -s /usr/share/fonts/type1/gsfonts /usr/share/fonts/default/Type1

# Make directory for flywheel spec (v0)
ENV FLYWHEEL /flywheel/v0
WORKDIR ${FLYWHEEL}

# Copy executable/manifest to Gear
COPY run ${FLYWHEEL}/run
COPY stat_metadata.py ${FLYWHEEL}/stat_metadata.py
COPY manifest.json ${FLYWHEEL}/manifest.json

# Configure entrypoint
ENTRYPOINT ["/flywheel/v0/run"]
