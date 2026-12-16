@echo off
py -3 -m pip install --user --upgrade "Pillow>=11.3" pillow-heif imageio-ffmpeg
if errorlevel 1 goto fail
py -3 -c "import pillow_heif,imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe()); from PIL import features; assert features.check('avif') and features.check('webp'); print('PASS WebP and AVIF')"
if errorlevel 1 goto fail
pause
exit /b 0
:fail
echo Check Python 3.10+ and py launcher. See README.
pause
exit /b 1
