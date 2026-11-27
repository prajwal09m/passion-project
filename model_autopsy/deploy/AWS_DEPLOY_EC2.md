# Model Autopsy on AWS EC2 (free-tier, public URL for judges)

Single service: FastAPI serves the built Vite `dist` + `/api` on one port.
Your `MODEL_API_KEY` lives only in `/home/ubuntu/model-autopsy.env` on the
server — judges see Meta answers, never the key.

## Step 1 — Launch the VM (AWS console, ~5 min)

1. EC2 → Launch instance → Name `model-autopsy` → Ubuntu 22.04 LTS (free-tier eligible) → instance type `t2.micro` (or `t3.micro`).
2. Key pair: create new `.pem`, download it (needed for SSH).
3. Network: allow SSH (22) from your IP, and open Custom TCP **8000** from `0.0.0.0/0` (judge traffic). Port 8000 is simplest; use 80 later with a reverse proxy if you prefer.
4. Storage: default 8 GB gp2/gp3 is fine. Launch.

## Step 2 — SSH in

```bash
chmod 400 model-autopsy-key.pem
ssh -i model-autopsy-key.pem ubuntu@<EC2-PUBLIC-DNS>
```

## Step 3 — Run the setup script (one command)

```bash
git clone --branch study/demand-zone-ai-autonomy-audit https://github.com/prajwal09m/passion-project.git ~/passion-project
bash ~/passion-project/model_autopsy/deploy/ec2-setup.sh
```

This installs Python/Node, clones the branch, creates `.venv`, installs
`model_autopsy/requirements.txt`, and builds `model_autopsy/frontend/dist`.

## Step 4 — Put your Meta key on the server ONLY

```bash
nano ~/model-autopsy.env
# file content (one line, never commit this file):
MODEL_API_KEY=your_real_key_here
```

`chmod 600 ~/model-autopsy.env`. This file is NOT in git (server-local).

## Step 5 — Start the service

```bash
sudo cp ~/passion-project/model_autopsy/deploy/model-autopsy.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now model-autopsy
sleep 5
curl http://localhost:8000/api/meta/status
```

Expect: `{"key_configured":true,"model_id":"muse-spark-1.3",...}`.

## Step 6 — Your share URL (give this to judges)

```
http://<EC2-PUBLIC-DNS>:8000/
```

Judges open it → upload CSV → Run Meta turn → report. Same-origin, no CORS
issues. Verify in an incognito window before sharing.

## Step 7 — After judging

```bash
sudo systemctl stop model-autopsy   # stop spend/surface
# optional: terminate the instance in the console to end all charges
```

## Troubleshooting

- `curl localhost:8000` refused → `sudo journalctl -u model-autopsy -n 100 --no-pager`
- Page loads but Meta turn says no key → `~/model-autopsy.env` typo or service started before the file existed → fix file, `sudo systemctl restart model-autopsy`
- Blank page on `/` → frontend not built → re-run `cd ~/passion-project/model_autopsy/frontend && npm install && npm run build`, then restart service
- Port blocked → EC2 security group must allow inbound 8000 from 0.0.0.0/0
