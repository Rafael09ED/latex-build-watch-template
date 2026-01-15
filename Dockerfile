# First stage: Install LaTeX packages
FROM ubuntu:22.04 as latex-base
ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# Install LaTeX packages in a separate layer
RUN apt-get update && apt-get install -y --no-install-recommends \
    texlive-latex-base \
    texlive-latex-recommended \
    texlive-latex-extra \
    texlive-xetex \
    texlive-fonts-recommended \
    texlive-fonts-extra \
    texlive-pictures \
    lmodern \
    make \
    inotify-tools \
    && rm -rf /var/lib/apt/lists/*

# Second stage: Build environment
FROM latex-base as builder
WORKDIR /builder

# Copy only the fonts first (this layer will be cached if fonts don't change)
COPY fonts/ /usr/local/share/fonts/

# Copy the rest of the files (this layer changes when source files change)
COPY . .

# Create build and output directories and set permissions
RUN mkdir -p build out && chmod -R 777 build out

# Default command
CMD ["/usr/bin/make", "watch"]
