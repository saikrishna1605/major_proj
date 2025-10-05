#!/bin/bash

# Traffic Sign Detection App Setup Script
# This script sets up the complete development environment

set -e

echo "🚀 Setting up Traffic Sign Detection App..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running on Windows
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
    IS_WINDOWS=true
else
    IS_WINDOWS=false
fi

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check Node.js
    if command -v node &> /dev/null; then
        NODE_VERSION=$(node --version)
        print_success "Node.js found: $NODE_VERSION"
    else
        print_error "Node.js not found. Please install Node.js >= 18.19.4"
        exit 1
    fi
    
    # Check Python
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version)
        print_success "Python found: $PYTHON_VERSION"
    elif command -v python &> /dev/null; then
        PYTHON_VERSION=$(python --version)
        print_success "Python found: $PYTHON_VERSION"
    else
        print_error "Python not found. Please install Python >= 3.9"
        exit 1
    fi
    
    # Check Git
    if command -v git &> /dev/null; then
        print_success "Git found"
    else
        print_error "Git not found. Please install Git"
        exit 1
    fi
}

# Setup ML environment
setup_ml_environment() {
    print_status "Setting up ML environment..."
    
    cd ml_model
    
    # Install Python dependencies
    print_status "Installing Python dependencies..."
    pip install -r requirements.txt 2>/dev/null || {
        print_warning "requirements.txt not found, installing basic dependencies..."
        pip install torch torchvision torchaudio
        pip install ultralytics
        pip install onnx onnxruntime
        pip install opencv-python
        pip install pillow
        pip install pyyaml
        pip install numpy
        pip install matplotlib
        pip install seaborn
        pip install pandas
    }
    
    # Setup YOLOv5
    if [ ! -d "yolov5" ]; then
        print_status "Cloning YOLOv5 repository..."
        git clone https://github.com/ultralytics/yolov5.git
    fi
    
    # Install YOLOv5 requirements
    if [ -f "yolov5/requirements.txt" ]; then
        print_status "Installing YOLOv5 requirements..."
        pip install -r yolov5/requirements.txt
    fi
    
    # Create dataset directories
    print_status "Creating dataset structure..."
    mkdir -p dataset/images/train dataset/images/val dataset/labels/train dataset/labels/val
    
    print_success "ML environment setup completed"
    cd ..
}

# Setup React Native environment
setup_rn_environment() {
    print_status "Setting up React Native environment..."
    
    cd frontend/TrafficSignDetection
    
    # Install dependencies
    print_status "Installing React Native dependencies..."
    npm install
    
    # Install additional dependencies
    print_status "Installing additional dependencies..."
    npm install react-native-vision-camera onnxruntime-react-native react-native-tts react-native-svg react-native-reanimated @react-native-async-storage/async-storage
    
    # For iOS (if on macOS)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        print_status "Installing iOS dependencies..."
        cd ios && pod install && cd ..
    fi
    
    print_success "React Native environment setup completed"
    cd ../..
}

# Create sample dataset
create_sample_dataset() {
    print_status "Creating sample dataset structure..."
    
    cd ml_model
    
    # Create sample data.yaml
    cat > data.yaml << EOF
# Traffic Sign Detection Dataset Configuration
train: ../dataset/images/train
val: ../dataset/images/val

# Number of classes
nc: 10

# Class names
names: 
  0: stop
  1: speed_limit_40
  2: speed_limit_60
  3: no_entry
  4: turn_left
  5: turn_right
  6: pedestrian_crossing
  7: yield
  8: horn_prohibited
  9: u_turn

# Additional configuration
download: False
path: ../dataset
EOF
    
    print_success "Sample dataset configuration created"
    cd ..
}

# Create requirements.txt for ML
create_ml_requirements() {
    print_status "Creating ML requirements file..."
    
    cd ml_model
    
    cat > requirements.txt << EOF
torch>=1.7.0
torchvision>=0.8.1
numpy>=1.18.5
opencv-python>=4.1.1
Pillow>=7.1.2
PyYAML>=5.3.1
requests>=2.23.0
scipy>=1.4.1
tqdm>=4.41.0
matplotlib>=3.2.2
seaborn>=0.11.0
pandas>=1.1.4
onnx>=1.12.0
onnxruntime>=1.12.0
onnx-simplifier>=0.4.1
tensorboard>=2.4.1
wandb>=0.12.0
clearml>=1.0.0
thop>=0.0.31
psutil
pycocotools>=2.0
ultralytics>=8.0.0
EOF
    
    print_success "ML requirements file created"
    cd ..
}

# Main setup function
main() {
    print_status "Starting Traffic Sign Detection App setup..."
    
    # Check prerequisites
    check_prerequisites
    
    # Create ML requirements
    create_ml_requirements
    
    # Setup ML environment
    setup_ml_environment
    
    # Setup React Native environment
    setup_rn_environment
    
    # Create sample dataset
    create_sample_dataset
    
    print_success "🎉 Setup completed successfully!"
    echo ""
    print_status "Next steps:"
    echo "1. Add your traffic sign images to ml_model/dataset/images/train and ml_model/dataset/images/val"
    echo "2. Add corresponding label files to ml_model/dataset/labels/train and ml_model/dataset/labels/val"
    echo "3. Train your model: cd ml_model && python train.py --img 416 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt"
    echo "4. Export to ONNX: python export.py --weights runs/train/exp/weights/best.pt --include onnx"
    echo "5. Copy model to app: cp runs/train/exp/weights/best.onnx ../frontend/TrafficSignDetection/assets/model/"
    echo "6. Run the app: cd ../frontend/TrafficSignDetection && npx react-native run-android"
    echo ""
    print_status "For detailed instructions, see README.md"
}

# Run main function
main "$@"
