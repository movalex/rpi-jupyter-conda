# rpi-jupyter-conda

Modern Jupyter Lab Container for Raspberry Pi with Python 3.11
----------
Run your own Jupyter Lab Server 24/7 on Raspberry Pi. Perfect for data science, IoT projects, and remote development. With port forwarding and DDNS, access your lab from anywhere.

This is a modern, secure Jupyter Lab container with Python 3.11 optimized for Raspberry Pi devices. Built with security and performance in mind.

## ✨ Key Features

* 🐍 **Python 3.11** - Latest stable Python with performance improvements
* 🔬 **JupyterLab 4.x** - Modern web-based interactive development environment  
* 🛡️ **Security Focused** - Non-root user, health checks, updated dependencies
* 🏗️ **Multi-Architecture** - Supports ARM64 and ARMv7 (Pi 3/4/5)
* 📦 **Scientific Stack** - NumPy, Pandas, Matplotlib, Scikit-learn pre-installed
* 🤖 **Raspberry Pi Ready** - GPIO, camera, and sensor libraries included
* 🐳 **Modern Docker** - Multi-stage builds, health checks, proper labeling
* 📁 **Persistent Storage** - Easy volume mounting for your projects

## 📋 Requirements

* Raspberry Pi 3/4/5 or compatible ARM device
* Docker Engine 20.10+ (BuildKit support recommended)
* 2GB+ RAM (4GB+ recommended for data science workloads)

## 🚀 Quick Start

### Simple Docker Run

First, install Docker on your Raspberry Pi:

```bash
curl -sSL https://get.docker.com | sh
```

Then pull and run the container:

```bash
# Pull the latest image
docker pull movalex/rpi-jupyter-conda:latest

# Simple run
docker run -d --init -p 8888:8888 movalex/rpi-jupyter-conda:latest

# With persistent storage (recommended)
docker run -d --init -p 8888:8888 \
  -v $HOME/jupyter-work:/home/jovyan/work \
  movalex/rpi-jupyter-conda:latest
```

### Using the Build Scripts

For building from source or using the included convenience scripts:

```bash
# Build the image locally
./build.sh

# Run with defaults
./run.sh

# Run with custom settings
./run.sh my-jupyter-image my-container 8889 /path/to/work
```

### Using Docker Compose (Recommended)

```bash
# Start Jupyter Lab
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

Now access your Jupyter Lab at `http://<raspberry-pi-ip>:8888`

## 📦 Included Scientific Packages

### Core Data Science Stack
- **NumPy** 1.24.x - Numerical computing foundation
- **Pandas** 2.0.x - Data manipulation and analysis  
- **Matplotlib** 3.7.x - Plotting and visualization
- **Seaborn** 0.12.x - Statistical data visualization
- **SciPy** 1.11.x - Scientific computing algorithms
- **Scikit-learn** 1.3.x - Machine learning library

### Interactive & Visualization  
- **Plotly** 5.15.x - Interactive plots and dashboards
- **IPywidgets** 8.1.x - Interactive notebook widgets

### Raspberry Pi Hardware Support
- **RPi.GPIO** - GPIO pin control
- **gpiozero** - Simple GPIO interface  
- **picamera2** - Camera module support
- **sense-hat** - Sense HAT sensor support

### Web & Utilities
- **Requests** 2.31.x - HTTP client library
- **BeautifulSoup4** 4.12.x - Web scraping toolkit

## ⚙️ Configuration

The container uses modern JupyterLab configuration with sensible defaults:

* **Default Interface**: JupyterLab (not classic notebook)  
* **Port**: 8888
* **Authentication**: Disabled by default (suitable for local development)
* **Working Directory**: `/home/jovyan/work`
* **User**: `jovyan` (UID 1000, GID 100) - unprivileged for security

### Custom Configuration

To use your own Jupyter configuration file:

```bash
docker run -d -p 8888:8888 \
  -v /path/to/your/jupyter_lab_config.py:/home/jovyan/.jupyter/jupyter_lab_config.py:ro \
  movalex/rpi-jupyter-conda:latest
```

### Adding Password Protection

For production use, add password protection:

1. **Generate password hash** in any Python environment:
```python
from jupyter_server.auth import passwd
passwd()  # Enter your desired password when prompted
```

2. **Create or update config file** with the generated hash:
```python
c.ServerApp.password = 'argon2:$argon2id...'  # Your generated hash  
c.ServerApp.token = ''  # Disable token when using password
c.ServerApp.ip = '0.0.0.0'
c.ServerApp.allow_origin = '*'
c.ServerApp.open_browser = False
```

3. **Mount the config file** when running:
```bash
docker run -d -p 8888:8888 \
  -v /path/to/jupyter_lab_config.py:/home/jovyan/.jupyter/jupyter_lab_config.py \
  movalex/rpi-jupyter-conda:latest
```

## 📁 Volume Mounts & Persistent Storage

### Basic Persistent Storage
```bash
docker run -d -p 8888:8888 \
  -v $HOME/jupyter-work:/home/jovyan/work \
  movalex/rpi-jupyter-conda:latest
```

### Comprehensive Setup with Multiple Mounts
```bash
docker run -d --init --name jupyter-rpi -p 8888:8888 \
  -v $HOME/jupyter-work:/home/jovyan/work \
  -v /etc/localtime:/etc/localtime:ro \
  -v $HOME/.jupyter:/home/jovyan/.jupyter \
  --restart unless-stopped \
  movalex/rpi-jupyter-conda:latest
```

### For GPIO Access (Hardware Projects)
```bash
docker run -d --privileged \
  -v /dev:/dev \
  -p 8888:8888 \
  -v $HOME/jupyter-work:/home/jovyan/work \
  movalex/rpi-jupyter-conda:latest
```

## 🔧 Container Management

### Access Container Shell
```bash
# Regular user access
docker exec -it <container-name> /bin/bash

# Root access (for system maintenance)
docker exec -it -u 0 <container-name> /bin/bash
```

### View Logs
```bash
# Follow logs in real-time
docker logs -f <container-name>

# Show recent logs
docker logs --tail 50 <container-name>
```

### Container Health Check
```bash
# Check container status and health
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Detailed health information
docker inspect --format='{{json .State.Health}}' <container-name>
```
## 🔒 Security & Production Deployment

### Development vs Production

**Development (Default)**
- No authentication required
- Suitable for local development only
- Direct access via HTTP

**Production Setup**  
1. **Enable Authentication** (password or token)
2. **Use HTTPS** with reverse proxy (nginx)  
3. **Configure Firewall** to restrict access
4. **Regular Updates** of base image and packages

### HTTPS with Nginx (Recommended for Production)
```bash
# Use the included docker-compose with nginx profile
docker-compose --profile with-proxy up -d
```

## 🧪 Building from Source

### Single Architecture Build
```bash
docker build -t rpi-jupyter-conda:latest .
```

### Multi-Architecture Build (Advanced)
```bash
# Create buildx builder  
docker buildx create --name multiarch --use
docker buildx inspect multiarch --bootstrap

# Build for multiple ARM platforms
docker buildx build \
  --platform linux/arm64,linux/arm/v7 \
  --tag rpi-jupyter-conda:latest \
  --push .
```

## 🩺 Troubleshooting

### Container Won't Start
```bash
# Check logs for errors
docker logs <container-name>

# Verify port availability
sudo netstat -tlnp | grep :8888
```

### Permission Issues
```bash
# Fix ownership of work directory
sudo chown -R 1000:100 /path/to/work

# Run with explicit user mapping
docker run --user 1000:100 ...
```

### Memory Issues on Raspberry Pi
```bash
# Check available memory
free -h

# Increase swap if needed (for intensive workloads)
sudo dphys-swapfile swapoff
sudo nano /etc/dphys-swapfile  # Increase CONF_SWAPSIZE to 2048
sudo dphys-swapfile setup
sudo dphys-swapfile swapon
```

### GPIO/Hardware Access Issues
```bash
# Ensure privileged mode for GPIO
docker run --privileged -v /dev:/dev ...

# Check GPIO permissions
ls -la /dev/gpio*
```

## 🆚 What's New in This Version

| Feature | Legacy (v1.x) | Modern (v2.x) |
|---------|---------------|---------------|
| **Base Image** | balena/rpi-raspbian | python:3.11-slim-bullseye |
| **Python Version** | 3.6.6 | 3.11.x |
| **Package Manager** | BerryConda 2.0.0 | pip (lighter, faster) |
| **Jupyter** | Notebook 5.x | JupyterLab 4.x |
| **Init System** | Tini 0.18.0 | Tini 0.19.0 |
| **Security** | Basic | Enhanced (health checks, non-root) |
| **Image Size** | ~1.5GB | ~800MB |
| **Architectures** | ARMv7 only | ARM64 + ARMv7 |
| **Performance** | Good | Significantly improved |

## 🤝 Contributing

1. Fork this repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test on actual Raspberry Pi hardware  
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## 📄 License

This project maintains the same license terms as the original repository.

## 🙏 Acknowledgments

- Original work by Alex Bogomolov
- BerryConda project (legacy support)  
- Jupyter Project for the excellent platform
- Raspberry Pi Foundation for amazing hardware
- Docker community for containerization best practices

---

**Need the legacy version?** The original Python 3.6.6 + BerryConda version is still available in the `legacy` branch.
