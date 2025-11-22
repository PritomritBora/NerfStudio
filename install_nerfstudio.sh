#!/bin/bash
# Nerfstudio Installation Script - Simple Version

set -e  # Exit on error

echo "=== Nerfstudio Installation ==="
echo ""

# Initialize conda for this session
export PATH="$HOME/miniconda3/bin:$PATH"
eval "$($HOME/miniconda3/bin/conda shell.bash hook)"

# Initialize conda permanently if not done
if ! grep -q "conda initialize" ~/.bashrc; then
    echo "Initializing conda in ~/.bashrc..."
    $HOME/miniconda3/bin/conda init bash
    echo "Conda initialized. You may need to restart your terminal after this script."
fi

echo "Creating nerfstudio environment with Python 3.10..."
conda create --name nerfstudio -y python=3.10

echo "Activating nerfstudio environment..."
conda activate nerfstudio

echo "Upgrading pip..."
pip install --upgrade pip

echo "Installing PyTorch with CUDA 11.8..."
pip install torch==2.1.2+cu118 torchvision==0.16.2+cu118 --extra-index-url https://download.pytorch.org/whl/cu118

echo "Verifying PyTorch installation..."
python -c "import torch; print(f'PyTorch {torch.__version__} installed, CUDA available: {torch.cuda.is_available()}')"

echo "Installing CUDA toolkit..."
conda install -c "nvidia/label/cuda-11.8.0" cuda-toolkit -y

echo "Installing ninja (required for tiny-cuda-nn)..."
pip install ninja

echo "Installing tiny-cuda-nn (this may take 5-10 minutes to compile)..."
# Set CUDA architecture for RTX 3060 (compute capability 8.6)
TCNN_CUDA_ARCHITECTURES=86 pip install git+https://github.com/NVlabs/tiny-cuda-nn/#subdirectory=bindings/torch

echo "Installing nerfstudio..."
pip install --upgrade setuptools
pip install -e .

echo "Installing COLMAP for video processing..."
conda install -c conda-forge colmap -y

echo "Installing CLI completion..."
ns-install-cli

echo ""
echo "=== Installation Complete! ==="
echo ""
echo "IMPORTANT: Run these commands to start using nerfstudio:"
echo ""
echo "  source ~/.bashrc"
echo "  conda activate nerfstudio"
echo ""
echo "Then process your video:"
echo "  ns-process-data video --data test.mp4 --output-dir data/custom"
