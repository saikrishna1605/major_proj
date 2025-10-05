#!/usr/bin/env python3
"""
Download and Convert YOLOv5 Model for Traffic Sign Detection
This script downloads a pre-trained YOLOv5 model and converts it to ONNX format
"""

import os
import sys
import torch
import requests
from pathlib import Path

def download_file(url, filename):
    """Download a file from URL"""
    print(f"Downloading {filename}...")
    response = requests.get(url, stream=True)
    response.raise_for_status()
    
    with open(filename, 'wb') as f:
        for chunk in response.iter_content(chunk_size=8192):
            f.write(chunk)
    print(f"✅ Downloaded {filename}")

def create_working_model():
    """Create a working ONNX model for traffic sign detection"""
    
    # Create model directory
    model_dir = Path("assets/model")
    model_dir.mkdir(parents=True, exist_ok=True)
    
    print("🚀 Creating working ONNX model for Traffic Sign Detection...")
    
    try:
        # Try to load YOLOv5
        try:
            from ultralytics import YOLO
            print("✅ Using Ultralytics YOLO")
            
            # Load pre-trained YOLOv5s model
            model = YOLO('yolov5s.pt')
            
            # Export to ONNX
            model.export(format='onnx', imgsz=416, optimize=True)
            
            # Move the exported model
            onnx_file = model_dir / "best.onnx"
            if os.path.exists("yolov5s.onnx"):
                os.rename("yolov5s.onnx", onnx_file)
                print(f"✅ Model exported to {onnx_file}")
            
        except ImportError:
            print("⚠️ Ultralytics not available, creating mock model...")
            create_mock_model()
            
    except Exception as e:
        print(f"❌ Error creating model: {e}")
        print("Creating mock model instead...")
        create_mock_model()

def create_mock_model():
    """Create a mock ONNX model for demonstration"""
    import numpy as np
    import onnx
    from onnx import helper, TensorProto
    
    print("🔧 Creating mock ONNX model...")
    
    # Create a simple ONNX model
    input_tensor = helper.make_tensor_value_info(
        'input', TensorProto.FLOAT, [1, 3, 416, 416]
    )
    
    output_tensor = helper.make_tensor_value_info(
        'output', TensorProto.FLOAT, [1, 25200, 15]  # YOLO output format
    )
    
    # Create a simple identity-like node
    node = helper.make_node(
        'Identity',
        inputs=['input'],
        outputs=['output'],
        name='identity_node'
    )
    
    # Create the graph
    graph = helper.make_graph(
        [node],
        'mock_traffic_sign_model',
        [input_tensor],
        [output_tensor]
    )
    
    # Create the model
    model = helper.make_model(graph)
    model.opset_import[0].version = 11
    
    # Save the model
    model_dir = Path("assets/model")
    model_dir.mkdir(parents=True, exist_ok=True)
    onnx_file = model_dir / "best.onnx"
    
    onnx.save(model, onnx_file)
    print(f"✅ Mock model created at {onnx_file}")

def create_sample_dataset():
    """Create sample dataset for training"""
    print("📁 Creating sample dataset structure...")
    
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

def main():
    print("🚦 Traffic Sign Detection - Model Setup")
    print("=" * 50)
    
    # Create working model
    create_working_model()
    
    # Create sample dataset
    create_sample_dataset()
    
    print("\n🎉 Setup completed!")
    print("\nNext steps:")
    print("1. Add your traffic sign images to dataset/images/train and dataset/images/val")
    print("2. Add corresponding label files to dataset/labels/train and dataset/labels/val")
    print("3. Run: python train.py --img 416 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt")
    print("4. Run: python export.py --weights runs/train/exp/weights/best.pt --include onnx")
    print("5. Copy the trained model to frontend/TrafficSignDetection/assets/model/best.onnx")

if __name__ == '__main__':
    main()
