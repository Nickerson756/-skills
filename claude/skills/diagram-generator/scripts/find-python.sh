#!/bin/bash
# 自动查找 Python 可执行文件（Windows 兼容）

# 常见的 Python 安装路径（Windows）
PYTHON_PATHS=(
  "/c/Users/$USER/AppData/Local/Programs/Python/Python313/python.exe"
  "/c/Users/$USER/AppData/Local/Programs/Python/Python312/python.exe"
  "/c/Users/$USER/AppData/Local/Programs/Python/Python311/python.exe"
  "/c/Users/$USER/AppData/Local/Programs/Python/Python310/python.exe"
  "/c/Python313/python.exe"
  "/c/Python312/python.exe"
  "/c/Python311/python.exe"
  "/c/Python310/python.exe"
  "python"
  "python3"
)

# 尝试每个路径
for py in "${PYTHON_PATHS[@]}"; do
  if command -v "$py" &> /dev/null 2>&1; then
    # 验证是否真的可以运行
    if "$py" --version &> /dev/null 2>&1; then
      echo "$py"
      exit 0
    fi
  fi
done

# 如果都找不到，返回错误
echo "ERROR: Python not found" >&2
exit 1
