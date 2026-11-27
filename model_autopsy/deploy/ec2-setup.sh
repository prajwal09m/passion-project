#!/bin/bash
# Model Autopsy — EC2 (Ubuntu 22.04) setup. Run once over SSH.
# Assumes: fresh t2.micro/t3.micro, security group opens 22 + 8000 (or 80).
set -euo pipefail

REPO_URL="https://github.com/prajwal09m/passion-project.git"
BRANCH="study/demand-zone-ai-autonomy-audit"
APP_DIR="$HOME/passion-project"

sudo apt-get update -y
sudo apt-get install -y python3 python3-venv python3-pip git nodejs npm

if [ ! -d "$APP_DIR" ]; then
  git clone --branch "$BRANCH" "$REPO_URL" "$APP_DIR"
fi
cd "$APP_DIR"
git pull origin "$BRANCH" || true

python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install -r model_autopsy/requirements.txt

cd model_autopsy/frontend
npm install
npm run build
cd ../..

echo "Setup done. Next:"
echo "  1. Put your key ONLY on the server: nano ~/model-autopsy.env  ->  MODEL_API_KEY=your_key_here"
echo "  2. sudo cp model_autopsy/deploy/model-autopsy.service /etc/systemd/system/"
echo "  3. sudo systemctl daemon-reload && sudo systemctl enable --now model-autopsy"
echo "  4. curl http://localhost:8000/api/meta/status"
