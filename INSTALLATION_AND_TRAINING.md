# Nerfstudio Installation and Training Guide

## System Requirements

- **GPU**: NVIDIA GPU with CUDA support (tested with RTX 3060)
- **OS**: Linux (Ubuntu/Debian)
- **CUDA**: Version 11.8 or compatible
- **Python**: 3.8-3.10 (we used 3.10)

## Installation Steps

### 1. Install Miniconda (if not already installed)

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
bash Miniconda3-latest-Linux-x86_64.sh
source ~/.bashrc
```

### 2. Create and Activate Environment

```bash
conda create --name nerfstudio -y python=3.10
conda activate nerfstudio
pip install --upgrade pip
```

### 3. Install PyTorch with CUDA 11.8

```bash
pip install torch==2.1.2+cu118 torchvision==0.16.2+cu118 --extra-index-url https://download.pytorch.org/whl/cu118
```

### 4. Install CUDA Toolkit

```bash
conda install -c "nvidia/label/cuda-11.8.0" cuda-toolkit -y
```

### 5. Install Dependencies

```bash
# Install ninja (required for compilation)
pip install ninja

# Install ffmpeg (for video processing)
conda install -c conda-forge ffmpeg -y

# Install COLMAP (for camera pose estimation)
sudo apt update
sudo apt install colmap -y
```

### 6. Fix NumPy Compatibility

**IMPORTANT**: PyTorch 2.1.2 requires NumPy 1.x

```bash
pip install "numpy<2.0" --force-reinstall
```

### 7. Install Nerfstudio

```bash
# From the nerfstudio repository directory
pip install --upgrade setuptools
pip install -e .
```

### 8. Install CLI Completion (Optional)

```bash
ns-install-cli
```

### 9. Verify Installation

```bash
# Check PyTorch and CUDA
python -c "import torch; print(f'PyTorch: {torch.__version__}'); print(f'CUDA available: {torch.cuda.is_available()}')"

# Check nerfstudio commands
ns-train --help
```

## Known Issues and Fixes

### Issue 1: COLMAP 3.13 Compatibility

The nerfstudio code needed updates for COLMAP 3.13+. We modified `nerfstudio/process_data/colmap_utils.py`:

- Changed `--SiftExtraction.use_gpu` to `--FeatureExtraction.use_gpu`
- Changed `--SiftMatching.use_gpu` to `--FeatureMatching.use_gpu`

These changes are version-aware and work with both old and new COLMAP versions.

### Issue 2: NumPy 2.x Incompatibility

PyTorch 2.1.2 was compiled against NumPy 1.x and crashes with NumPy 2.x. Always use:

```bash
pip install "numpy<2.0"
```

### Issue 3: Qt Display Issues with COLMAP

If COLMAP crashes with Qt errors, set:

```bash
export QT_QPA_PLATFORM=offscreen
```

## Training on Custom Video

### Step 1: Set Environment Variable (IMPORTANT)

**Before processing any video, set this environment variable to avoid Qt crashes:**

```bash
export QT_QPA_PLATFORM=offscreen
```

Add this to your `~/.bashrc` to make it permanent:
```bash
echo 'export QT_QPA_PLATFORM=offscreen' >> ~/.bashrc
source ~/.bashrc
```

### Step 2: Process Your Video

```bash
# Extract frames and compute camera poses using COLMAP
ns-process-data video --data test.mp4 --output-dir data/custom
```

**What this does:**
- Extracts 300-360 frames from your video
- Runs COLMAP feature extraction (GPU accelerated)
- Runs COLMAP feature matching (GPU accelerated)
- Performs bundle adjustment to compute camera poses
- Creates downscaled versions (2x, 4x, 8x) for faster training

**Processing time**: 10-30 minutes depending on video length and GPU

### Step 3: Train the Model

```bash
# Train using nerfacto model with COLMAP dataparser
ns-train nerfacto --data data/custom colmap
```

**Training Configuration:**
- **Model**: nerfacto (recommended for real-world scenes)
- **Dataparser**: colmap (reads COLMAP sparse reconstruction)
- **Max iterations**: 30,000 (default)
- **Batch size**: 4,096 rays per batch
- **Viewer**: Automatically launches at http://localhost:7007

**Training time**: 20-60 minutes on RTX 3060

### Step 4: Monitor Training

The web viewer opens automatically at `http://localhost:7007`. You can:
- View the 3D reconstruction in real-time
- Rotate and explore the scene
- Change rendering settings
- View different outputs (RGB, depth, normals)

### Step 5: Training Output

Training saves to: `outputs/custom/nerfacto/[timestamp]/`

Contains:
- `config.yml` - Training configuration
- `nerfstudio_models/` - Model checkpoints (saved every 2000 steps)
- Training logs and metrics

## Video Processing Tips

For best results:
1. **Video Quality**: Use high-resolution, well-lit videos
2. **Camera Movement**: Move slowly and smoothly around the subject
3. **Coverage**: Capture from multiple angles (360° if possible)
4. **Avoid**: Motion blur, reflective surfaces, moving objects
5. **Length**: 30-60 seconds is usually sufficient

## Advanced Training Options

### Adjust Number of Iterations

```bash
ns-train nerfacto --data data/custom colmap --max-num-iterations 50000
```

### Reduce Memory Usage

```bash
ns-train nerfacto --data data/custom colmap \
  --pipeline.model.num-rays-per-chunk 4096
```

### Train Without Viewer (Faster)

```bash
ns-train nerfacto --data data/custom colmap --vis viewer+tensorboard
```

### Resume Training from Checkpoint

```bash
ns-train nerfacto --data data/custom colmap \
  --load-dir outputs/custom/nerfacto/[timestamp]/nerfstudio_models
```

## Exporting Results

### Render Video

```bash
# First, create a camera path in the viewer (RENDER tab)
# Then render the video
ns-render camera-path \
  --load-config outputs/custom/nerfacto/[timestamp]/config.yml \
  --camera-path-filename [path.json] \
  --output-path renders/output.mp4
```

### Export Point Cloud

```bash
ns-export pointcloud \
  --load-config outputs/custom/nerfacto/[timestamp]/config.yml \
  --output-dir exports/pointcloud/
```

### View Trained Model

```bash
ns-viewer --load-config outputs/custom/nerfacto/[timestamp]/config.yml
```

## Available Models

- `nerfacto` - Best for real-world scenes (recommended)
- `instant-ngp` - Faster training, good for bounded scenes
- `splatfacto` - 3D Gaussian Splatting, very fast rendering
- `vanilla-nerf` - Original NeRF (slower, for research)

List all models:
```bash
ns-train --help
```

## Troubleshooting

### CUDA Out of Memory

Reduce batch size:
```bash
ns-train nerfacto --data data/custom colmap \
  --pipeline.datamanager.train-num-rays-per-batch 2048
```

### Training Too Slow

Use downscaled images:
```bash
ns-train nerfacto --data data/custom colmap \
  --pipeline.datamanager.dataparser.downscale-factor 2
```

### Poor Quality Results

- Increase training iterations: `--max-num-iterations 50000`
- Check camera poses in viewer - bad COLMAP reconstruction will fail
- Ensure good video quality and coverage

## Environment Variables

Useful environment variables:

```bash
# Run COLMAP without display
export QT_QPA_PLATFORM=offscreen

# Suppress NumPy warnings
export PYTHONWARNINGS="ignore"

# Set CUDA device
export CUDA_VISIBLE_DEVICES=0
```

## Quick Reference Commands

```bash
# Activate environment
conda activate nerfstudio

# Process video
ns-process-data video --data video.mp4 --output-dir data/scene

# Train model
ns-train nerfacto --data data/scene colmap

# View trained model
ns-viewer --load-config outputs/scene/nerfacto/[timestamp]/config.yml

# Render video
ns-render camera-path --load-config [config.yml] --camera-path-filename [path.json]

# Export point cloud
ns-export pointcloud --load-config [config.yml] --output-dir exports/
```

## Resources

- **Documentation**: https://docs.nerf.studio/
- **Discord**: https://discord.gg/uMbNqcraFc
- **GitHub**: https://github.com/nerfstudio-project/nerfstudio
- **Paper**: https://arxiv.org/abs/2302.04264

## Summary of Our Installation

**System**: Ubuntu with RTX 3060 (12GB VRAM)
**Python**: 3.10
**PyTorch**: 2.1.2+cu118
**CUDA**: 11.8
**NumPy**: 1.26.4 (must be <2.0)
**COLMAP**: 3.13 (system package)

**Key modifications made**:
1. Updated `nerfstudio/process_data/colmap_utils.py` for COLMAP 3.13 compatibility
2. Downgraded NumPy to 1.x for PyTorch compatibility
3. Used system COLMAP instead of conda version

**Training command used**:
```bash
ns-train nerfacto --data data/custom colmap
```

This configuration successfully trained on a custom video with GPU acceleration.
