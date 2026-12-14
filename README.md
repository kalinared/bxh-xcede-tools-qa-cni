[![Docker Pulls](https://img.shields.io/docker/pulls/flywheel/bxh-xcede-tools-qa.svg)](https://hub.docker.com/r/flywheel/bxh-xcede-tools-qa/)
[![Docker Stars](https://img.shields.io/docker/stars/flywheel/bxh-xcede-tools-qa.svg)](https://hub.docker.com/r/flywheel/bxh-xcede-tools-qa/)

## flywheel/bxh-xcede-tools-qa-cni
Build context for a [Flywheel Gear](https://github.com/flywheel-io/gears/tree/master/spec) to execute bxh-xcede-tools QA using `fmriqa_generate.pl` and `fmriqa_phantomqa.pl`.

### Description
These tools perform QA (quality assurance) calculations and produce images, graphs, and/or XML data as output. fmriqa_phantomqa.pl and fmriqa_generate.pl produce an HTML report with various QA measures. fmriqa_phantomqa.pl was designed for fMRI images of the BIRN stability phantom, and fmriqa_generate.pl has been used for human fMRI data.

### Build the Image

#### 1. Download the BXH/XCEDE tools tarball
NITRC blocks scripted downloads with a bot check, so the build can't fetch this file itself. Download it once in a web browser and save it in the root of this repo, next to the `Dockerfile`:

https://www.nitrc.org/frs/download.php/10144/bxh_xcede_tools-1.11.14-lsb30.x86_64.tgz

Keep the filename exactly `bxh_xcede_tools-1.11.14-lsb30.x86_64.tgz`. The `Dockerfile` copies it into the image with `ADD`. The file is listed in `.gitignore` and should not be committed.

To confirm you got the real tarball and not the bot-check HTML page:
```
file bxh_xcede_tools-1.11.14-lsb30.x86_64.tgz   # should say "gzip compressed data"
```

#### 2. Build
Clone the repo, then build with the Flywheel CLI:
```
fw-beta gear build .
```
or with Docker directly:
```
docker build -t flywheel/bxh-xcede-tools-qa-cni:1.0.3_1.11.14 ./
```
The image is always built for `linux/amd64`, since AFNI and BXH are x86_64 only. On Apple Silicon Macs it runs under emulation, which is slower. Add `--no-cache` only when you want a completely fresh build.

#### 3. Upload to Flywheel
```
fw-beta login        # skip if `fw-beta login --status` shows you're logged in
fw-beta gear upload
```

### Inputs
The input to this gear can be either a zip, a tgz, or a directory containing DICOMs.

### Outputs
A summary HTML file is the sole output of this gear - prefixed with the name of the input DICOM archive, like so:
```
output_html_file="${OUTPUT_DIR}"/`basename "$dicom_input"`_fmriqa.qa.html
```

### Options
Default options are set in `manifest.json` and copied to the container on build. Defaults are then loaded by the `run` script when the algorithm is executed.

### Example Docker Usage
While this Gear is meant for execution within a Flywheel instance, you can run it locally with the following command.

```
# Be sure the input file (DICOM archive or files) resides in ./input/fmri_dicom_input/:
docker run -ti --rm \
      -v `pwd`/input:/flywheel/v0/input \
      -v `pwd`/output:/flywheel/v0/output \
      flywheel/bxh-xcede-tools-qa-cni
```
