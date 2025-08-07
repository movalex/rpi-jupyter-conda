# Modern Jupyter Notebook for Raspberry Pi with Python 3.11
# Multi-stage build for optimized image size

FROM python:3.11-slim-bullseye as base

LABEL maintainer="Alex Bogomolov <mail@abogomolov.com>"
LABEL description="Minimal Jupyter Notebook for Raspberry Pi with Python 3.11"
LABEL version="2.0"

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    locales \
    ca-certificates \
    wget \
    curl \
    git \
    build-essential \
    fonts-liberation \
    && echo "en_US.UTF-8 UTF-8" > /etc/locale.gen \
    && locale-gen \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create user and directories
ENV NB_USER=jovyan \
    NB_UID=1000 \
    NB_GID=100 \
    HOME=/home/jovyan \
    LC_ALL=en_US.UTF-8 \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US.UTF-8

RUN groupadd -g $NB_GID $NB_USER && \
    useradd -m -s /bin/bash -N -u $NB_UID -g $NB_GID $NB_USER && \
    chmod g+w /etc/passwd /etc/group

# Create working directories
RUN mkdir -p $HOME/work $HOME/.jupyter && \
    chown -R $NB_USER:$NB_GID $HOME

# Switch to non-root user
USER $NB_UID

# Upgrade pip and install Python packages
RUN pip install --upgrade pip setuptools wheel

# Install Jupyter and scientific packages
RUN pip install --no-cache-dir \
    jupyterlab==4.0.* \
    notebook==7.0.* \
    jupyterhub==4.0.* \
    ipywidgets==8.1.* \
    numpy==1.24.* \
    pandas==2.0.* \
    matplotlib==3.7.* \
    seaborn==0.12.* \
    scipy==1.11.* \
    scikit-learn==1.3.* \
    plotly==5.15.* \
    requests==2.31.* \
    beautifulsoup4==4.12.*

# Install additional useful packages for Raspberry Pi
RUN pip install --no-cache-dir \
    RPi.GPIO \
    gpiozero \
    picamera2 \
    sense-hat

# Create minimal Jupyter configuration
RUN echo "c.ServerApp.ip = '0.0.0.0'" > $HOME/.jupyter/jupyter_lab_config.py && \
    echo "c.ServerApp.allow_origin = '*'" >> $HOME/.jupyter/jupyter_lab_config.py && \
    echo "c.ServerApp.open_browser = False" >> $HOME/.jupyter/jupyter_lab_config.py && \
    echo "c.ServerApp.token = ''" >> $HOME/.jupyter/jupyter_lab_config.py && \
    echo "c.ServerApp.password = ''" >> $HOME/.jupyter/jupyter_lab_config.py

# Set up SSL certificate path
RUN echo "cacert=/etc/ssl/certs/ca-certificates.crt" > $HOME/.curlrc

# Switch back to root for final setup
USER root

# Create a healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8888/api || exit 1

# Expose port
EXPOSE 8888

# Set working directory
WORKDIR $HOME/work

# Final user switch
USER $NB_UID

# Configure entrypoint and command
CMD ["jupyter", "lab", "--no-browser"]
