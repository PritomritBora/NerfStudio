# Nerfstudio Training Guide for Your Custom Video

## Quick Start

### Step 1: Install Nerfstudio

Run the installation script:
```bash
chmod +x setup_nerfstudio.sh
./setup_nerfstudio.sh
```

After installation, restart your terminal and activate the environment:
```bash
conda activate nerfstudio
```

### Step 2: Process Your Video

Convert your video into a format nerfstudio can use (extracts frames and computes camera poses using COLMAP):

```bash
ns-process-data video --data test.mp4 --output-dir data/custom
```

**Note**: This step can take 10-30 minutes depending on video length and quality. COLMAP needs to be installed separately:
```bash
conda install -c conda-forge colmap
```

### Step 3: Train the Model

Train a nerfacto model (recommended for real-world scenes):

```bash
ns-train nerfacto --data data/custom
```

Training will:
- Show progress in the terminal
- Launch a web viewer at http://localhost:7007
- Save checkpoints to `outputs/` directory

**Training time**: 20-60 minutes depending on scene complexity and GPU.

### Step 4: View Results

The viewer will automatically open during training. You can:
- Rotate and explore the 3D scene
- Change rendering settings
- View different output types (RGB, depth, normals, etc.)

### Step 5: Export Results

#### Render a video:
```bash
ns-render camera-path --load-config outputs/custom/nerfacto/[timestamp]/config.yml --camera-path-filename [path_file] --output-path renders/output.mp4
```

#### Export point cloud:
```bash
ns-export pointcloud --load-config outputs/custom/nerfacto/[timestamp]/config.yml --output-dir exports/pointcloud/
```

## Alternative: Quick Test with Sample Data

If you want to test the installation first:

```bash
# Download sample data
ns-download-data nerfstudio --capture-name=poster

# Train on sample data
ns-train nerfacto --data data/nerfstudio/poster
```

## Tips for Better Results

1. **Video Quality**: Use high-resolution, well-lit videos
2. **Camera Movement**: Move slowly and smoothly around the object/scene
3. **Coverage**: Capture the scene from multiple angles
4. **Avoid**: Motion blur, reflective surfaces, moving objects

## Troubleshooting

### COLMAP Installation Issues
If COLMAP fails to install via conda:
```bash
# Try from source or use apt
sudo apt-get install colmap
```

### CUDA/GPU Issues
Verify CUDA is working:
```bash
python -c "import torch; print(torch.cuda.is_available())"
```

### Out of Memory
Reduce batch size or image resolution:
```bash
ns-train nerfacto --data data/custom --pipeline.model.num-rays-per-chunk 4096
```

## Model Options

- `nerfacto`: Best for real-world scenes (recommended)
- `instant-ngp`: Faster training, good for bounded scenes
- `splatfacto`: 3D Gaussian Splatting, very fast rendering
- `vanilla-nerf`: Original NeRF (slower, for research)

List all models:
```bash
ns-train --help
```

## Next Steps

- Experiment with different models
- Try different camera paths for rendering
- Export and use your 3D models in other applications
- Check the docs: https://docs.nerf.studio/
