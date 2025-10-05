@echo off
REM Traffic Sign Detection App Setup Script for Windows
REM This script sets up the complete development environment

echo 🚀 Setting up Traffic Sign Detection App...

REM Check prerequisites
echo [INFO] Checking prerequisites...

REM Check Node.js
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js not found. Please install Node.js ^>= 18.19.4
    pause
    exit /b 1
) else (
    for /f "tokens=*" %%i in ('node --version') do echo [SUCCESS] Node.js found: %%i
)

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    python3 --version >nul 2>&1
    if %errorlevel% neq 0 (
        echo [ERROR] Python not found. Please install Python ^>= 3.9
        pause
        exit /b 1
    ) else (
        for /f "tokens=*" %%i in ('python3 --version') do echo [SUCCESS] Python found: %%i
    )
) else (
    for /f "tokens=*" %%i in ('python --version') do echo [SUCCESS] Python found: %%i
)

REM Check Git
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Git not found. Please install Git
    pause
    exit /b 1
) else (
    echo [SUCCESS] Git found
)

REM Setup ML environment
echo [INFO] Setting up ML environment...
cd ml_model

REM Install Python dependencies
echo [INFO] Installing Python dependencies...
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
pip install tqdm
pip install scipy
pip install requests

REM Setup YOLOv5
if not exist "yolov5" (
    echo [INFO] Cloning YOLOv5 repository...
    git clone https://github.com/ultralytics/yolov5.git
)

REM Install YOLOv5 requirements
if exist "yolov5\requirements.txt" (
    echo [INFO] Installing YOLOv5 requirements...
    pip install -r yolov5\requirements.txt
)

REM Create dataset directories
echo [INFO] Creating dataset structure...
if not exist "dataset" mkdir dataset
if not exist "dataset\images" mkdir dataset\images
if not exist "dataset\images\train" mkdir dataset\images\train
if not exist "dataset\images\val" mkdir dataset\images\val
if not exist "dataset\labels" mkdir dataset\labels
if not exist "dataset\labels\train" mkdir dataset\labels\train
if not exist "dataset\labels\val" mkdir dataset\labels\val

echo [SUCCESS] ML environment setup completed
cd ..

REM Setup React Native environment
echo [INFO] Setting up React Native environment...
cd frontend\TrafficSignDetection

REM Install dependencies
echo [INFO] Installing React Native dependencies...
npm install

REM Install additional dependencies
echo [INFO] Installing additional dependencies...
npm install react-native-vision-camera onnxruntime-react-native react-native-tts react-native-svg react-native-reanimated @react-native-async-storage/async-storage

echo [SUCCESS] React Native environment setup completed
cd ..\..

REM Create sample dataset
echo [INFO] Creating sample dataset structure...
cd ml_model

REM Create sample data.yaml
(
echo # Traffic Sign Detection Dataset Configuration
echo train: ../dataset/images/train
echo val: ../dataset/images/val
echo.
echo # Number of classes
echo nc: 10
echo.
echo # Class names
echo names: 
echo   0: stop
echo   1: speed_limit_40
echo   2: speed_limit_60
echo   3: no_entry
echo   4: turn_left
echo   5: turn_right
echo   6: pedestrian_crossing
echo   7: yield
echo   8: horn_prohibited
echo   9: u_turn
echo.
echo # Additional configuration
echo download: False
echo path: ../dataset
) > data.yaml

echo [SUCCESS] Sample dataset configuration created
cd ..

echo.
echo [SUCCESS] 🎉 Setup completed successfully!
echo.
echo [INFO] Next steps:
echo 1. Add your traffic sign images to ml_model\dataset\images\train and ml_model\dataset\images\val
echo 2. Add corresponding label files to ml_model\dataset\labels\train and ml_model\dataset\labels\val
echo 3. Train your model: cd ml_model ^&^& python train.py --img 416 --batch 16 --epochs 50 --data data.yaml --weights yolov5s.pt
echo 4. Export to ONNX: python export.py --weights runs\train\exp\weights\best.pt --include onnx
echo 5. Copy model to app: copy runs\train\exp\weights\best.onnx ..\frontend\TrafficSignDetection\assets\model\
echo 6. Run the app: cd ..\frontend\TrafficSignDetection ^&^& npx react-native run-android
echo.
echo [INFO] For detailed instructions, see README.md
echo.
pause
