#!/bin/bash
# Script to install tiny-cuda-nn with proper environment setup

set -e

echo "=== Installing tiny-cuda-nn for RTX 3060 ==="
echo ""

# Activate environment
eval "$(conda shell.bash hook)"
conda activate nerfstudio

# Set environment variables
export CUDA_HOME=$CONDA_PREFIX
export PATH=$CUDA_HOME/bin:$PATH
export LD_LIBRARY_PATH=$CUDA_HOME/lib:$LD_LIBRARY_PATH
export TCNN_CUDA_ARCHITECTURES=86

echo "CUDA_HOME: $CUDA_HOME"
echo "nvcc version:"
nvcc --version

echo ""
echo "Checking PyTorch..."
python -c "import torch; print(f'PyTorch: {torch.__version__}'); print(f'CUDA available: {torch.cuda.is_available()}'); print(f'CUDA version: {torch.version.cuda}')"

echo ""
echo "Installing tiny-cuda-nn..."
echo "This will take 5-10 minutes. Compiling CUDA kernels..."

# Try installation with verbose output
pip install --no-build-isolation --verbose git+https://github.com/NVlabs/tiny-cuda-nn/#subdirectory=bindings/torch 2>&1 | tee tinycudann_install.log

echo ""
echo "Installation complete!"
