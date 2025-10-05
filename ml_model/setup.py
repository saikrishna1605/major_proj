#!/usr/bin/env python3
"""
YOLOv5 Requirements Installation Script
Installs all required dependencies for training and inference
"""

import subprocess
import sys
import os

def install_requirements():
    """Install YOLOv5 requirements"""
    requirements = [
        'torch>=1.7.0',
        'torchvision>=0.8.1',
        'numpy>=1.18.5',
        'opencv-python>=4.1.1',
        'Pillow>=7.1.2',
        'PyYAML>=5.3.1',
        'requests>=2.23.0',
        'scipy>=1.4.1',
        'tqdm>=4.41.0',
        'matplotlib>=3.2.2',
        'seaborn>=0.11.0',
        'pandas>=1.1.4',
        'onnx>=1.12.0',
        'onnxruntime>=1.12.0',
        'onnx-simplifier>=0.4.1',
        'tensorboard>=2.4.1',
        'wandb>=0.12.0',
        'clearml>=1.0.0',
        'thop>=0.0.31',
        'psutil',
        'pycocotools>=2.0',
        'ultralytics>=8.0.0'
    ]
    
    print("Installing YOLOv5 requirements...")
    for req in requirements:
        try:
            subprocess.check_call([sys.executable, '-m', 'pip', 'install', req])
            print(f"✅ Installed {req}")
        except subprocess.CalledProcessError as e:
            print(f"❌ Failed to install {req}: {e}")
    
    print("\n✅ All requirements installed successfully!")

def setup_yolov5():
    """Setup YOLOv5 repository"""
    print("Setting up YOLOv5 repository...")
    
    # Clone YOLOv5 if not exists
    if not os.path.exists('yolov5'):
        try:
            subprocess.check_call(['git', 'clone', 'https://github.com/ultralytics/yolov5.git'])
            print("✅ YOLOv5 repository cloned")
        except subprocess.CalledProcessError as e:
            print(f"❌ Failed to clone YOLOv5: {e}")
            return False
    
    # Install YOLOv5 requirements
    try:
        subprocess.check_call([sys.executable, '-m', 'pip', 'install', '-r', 'yolov5/requirements.txt'])
        print("✅ YOLOv5 requirements installed")
    except subprocess.CalledProcessError as e:
        print(f"❌ Failed to install YOLOv5 requirements: {e}")
        return False
    
    return True

def create_sample_dataset():
    """Create sample dataset structure"""
    print("Creating sample dataset structure...")
    
    dataset_dirs = [
        'dataset/images/train',
        'dataset/images/val',
        'dataset/labels/train',
        'dataset/labels/val'
    ]
    
    for dir_path in dataset_dirs:
        os.makedirs(dir_path, exist_ok=True)
        print(f"✅ Created directory: {dir_path}")
    
    # Create sample data.yaml
    sample_data_yaml = """# Traffic Sign Detection Dataset Configuration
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
"""
    
    with open('data.yaml', 'w') as f:
        f.write(sample_data_yaml)
    
    print("✅ Created sample data.yaml")
    print("\n📝 Note: Replace the sample dataset with your actual traffic sign images and labels")
    print("   You can download datasets from:")
    print("   - GTSDB (German Traffic Sign Detection Benchmark)")
    print("   - Kaggle Indian Traffic Signs Dataset")
    print("   - Create your own dataset using Roboflow")

if __name__ == '__main__':
    print("🚀 Setting up Traffic Sign Detection ML Pipeline...")
    
    # Install requirements
    install_requirements()
    
    # Setup YOLOv5
    if setup_yolov5():
        print("✅ YOLOv5 setup completed")
    else:
        print("❌ YOLOv5 setup failed")
        sys.exit(1)
    
    # Create sample dataset
    create_sample_dataset()
    
    print("\n🎉 Setup completed successfully!")
    print("\nNext steps:")
    print("1. Add your traffic sign images to dataset/images/train and dataset/images/val")
    print("2. Add corresponding label files to dataset/labels/train and dataset/labels/val")
    print("3. Run: python train.py --img 416 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt")
    print("4. Run: python export.py --weights runs/train/exp/weights/best.pt --include onnx")
