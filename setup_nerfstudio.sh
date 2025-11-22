#!/bin/bash
# Nerfstudio Installation Script

echo "=== Nerfstudio Installation Script ==="
echo ""

# Check if conda is available
if ! command -v conda &> /dev/null; then
    echo "Conda not found. Installing Miniconda..."
    wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh
    bash miniconda.sh -b -p $HOME/miniconda3
    rm miniconda.sh
    
    # Initialize conda
    eval "$($HOME/miniconda3/bin/conda shell.bash hook)"
    conda init bash
    
    echo "Conda installed. Please restart your terminal and run this script again."
    exit 0
fi

echo "Creating nerfstudio environment..."
conda create --name nerfstudio -y python=3.10
eval "$(conda shell.bash hook)"
conda activate nerfstudio

echo "Upgrading pip..."
pip install --upgrade pip

echo "Installing PyTorch with CUDA 11.8..."
pip install torch==2.1.2+cu118 torchvision==0.16.2+cu118 --extra-index-url https://download.pytorch.org/whl/cu118

echo "Installing CUDA toolkit..."
conda install -c "nvidia/label/cuda-11.8.0" cuda-toolkit -y

echo "Installing tiny-cuda-nn..."
pip install ninja git+https://github.com/NVlabs/tiny-cuda-nn/#subdirectory=bindings/torch

echo "Installing nerfstudio from source..."
pip install --upgrade pip setuptools
pip install -e .

echo "Installing tab completion..."
ns-install-cli

echo ""
echo "=== Installation Complete! ==="
echo ""
echo "To activate the environment in the future, run:"
echo "  conda activate nerfstudio"
echo ""
echo "Next steps:"
echo "  1. Process your video: ns-process-data video --data test.mp4 --output-dir data/custom"
echo "  2. Train the model: ns-train nerfacto --data data/custom"
