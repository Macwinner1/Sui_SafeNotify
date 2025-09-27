@echo off
echo Setting up Sui client...
(
echo y
echo.
echo testnet
echo 0
) | sui client
echo Sui client setup complete.
pause