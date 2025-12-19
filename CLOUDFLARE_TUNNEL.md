# 🌐 Cloudflare Tunnel Setup Guide

This guide will help you set up Cloudflare Tunnel to expose your local PermitPro application via `permit.permitpro.icu`.

## 🎯 **What is Cloudflare Tunnel?**

Cloudflare Tunnel (formerly Argo Tunnel) allows you to expose your local development server to the internet securely without opening firewall ports or using port forwarding. It's free and perfect for development!

## 📋 **Prerequisites**

1. **Cloudflare account** (free at [cloudflare.com](https://cloudflare.com))
2. **Domain `permitpro.icu`** added to Cloudflare
3. **Docker running locally**
4. **Application running on `localhost:8000`**

## 🚀 **Step 1: Install Cloudflare Tunnel (cloudflared)**

### **macOS**
```bash
# Using Homebrew
brew install cloudflare/cloudflare/cloudflared

# Or download directly
curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-amd64 -o cloudflared
chmod +x cloudflared
sudo mv cloudflared /usr/local/bin/
```

### **Linux**
```bash
# Download and install
curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 -o cloudflared
chmod +x cloudflared
sudo mv cloudflared /usr/local/bin/
```

### **Windows**
Download from: https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe

## 🔐 **Step 2: Login to Cloudflare**

```bash
# Authenticate with Cloudflare
cloudflared tunnel login

# This will open your browser to authorize the tunnel
# After authorization, credentials will be saved to:
# ~/.cloudflared/cert.pem (macOS/Linux)
# C:\Users\YourUsername\.cloudflared\cert.pem (Windows)
```

## 🏗️ **Step 3: Create a Tunnel**

```bash
# Create a new tunnel
cloudflared tunnel create permitpro-local

# This will output a Tunnel ID (save this!)
# Example: abc123def456-7890-1234-5678-abcdef123456
```

## ⚙️ **Step 4: Configure the Tunnel**

Create a configuration file for your tunnel:

```bash
# Create config directory
mkdir -p ~/.cloudflared

# Create config file
cat > ~/.cloudflared/config.yml << EOF
tunnel: YOUR_TUNNEL_ID_HERE
credentials-file: /Users/YOUR_USERNAME/.cloudflared/YOUR_TUNNEL_ID.json

ingress:
  # Route permit.permitpro.icu to localhost:8000
  - hostname: permit.permitpro.icu
    service: http://localhost:8000
  
  # Catch-all rule (must be last)
  - service: http_status:404
EOF
```

**Important**: Replace:
- `YOUR_TUNNEL_ID_HERE` with your actual Tunnel ID
- `/Users/YOUR_USERNAME/.cloudflared/YOUR_TUNNEL_ID.json` with the actual path to your credentials file

## 🌍 **Step 5: Create DNS Record**

```bash
# Create CNAME record pointing to your tunnel
cloudflared tunnel route dns permitpro-local permit.permitpro.icu
```

**Alternative**: Manually create DNS record in Cloudflare Dashboard:
1. Go to Cloudflare Dashboard → DNS → Records
2. Click "Add record"
3. Type: `CNAME`
4. Name: `permit`
5. Target: `YOUR_TUNNEL_ID.cfargotunnel.com`
6. Proxy status: Proxied (orange cloud)
7. Click "Save"

## 🚀 **Step 6: Start Your Local Application**

```bash
# Make sure your app is running locally
./deploy.sh

# Or manually
docker-compose up -d

# Verify it's running
curl http://localhost:8000/api/permits
```

## 🔌 **Step 7: Start the Tunnel**

```bash
# Start the tunnel (runs in foreground)
cloudflared tunnel run permitpro-local

# Or run in background (macOS/Linux)
cloudflared tunnel run permitpro-local > /tmp/cloudflared.log 2>&1 &

# On Windows (PowerShell)
Start-Process cloudflared -ArgumentList "tunnel run permitpro-local" -WindowStyle Hidden
```

## ✅ **Step 8: Test Your Setup**

1. **Visit**: https://permit.permitpro.icu/api/permits
2. **You should see**: Your API response (JSON data)
3. **SSL**: Automatically handled by Cloudflare (HTTPS is free!)

## 🔄 **Step 9: Run Tunnel Automatically (Optional)**

### **macOS (using LaunchDaemon)**

```bash
# Create plist file
sudo nano /Library/LaunchDaemons/com.cloudflare.cloudflared.plist
```

Add this content:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.cloudflare.cloudflared</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/local/bin/cloudflared</string>
        <string>tunnel</string>
        <string>run</string>
        <string>permitpro-local</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
```

Load the service:
```bash
sudo launchctl load /Library/LaunchDaemons/com.cloudflare.cloudflared.plist
```

### **Linux (using systemd)**

```bash
# Create service file
sudo nano /etc/systemd/system/cloudflared.service
```

Add this content:
```ini
[Unit]
Description=Cloudflare Tunnel
After=network.target

[Service]
Type=simple
User=YOUR_USERNAME
ExecStart=/usr/local/bin/cloudflared tunnel run permitpro-local
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable cloudflared
sudo systemctl start cloudflared
sudo systemctl status cloudflared
```

### **Windows (using Task Scheduler)**

1. Open Task Scheduler
2. Create Basic Task
3. Name: "Cloudflare Tunnel"
4. Trigger: "When the computer starts"
5. Action: "Start a program"
6. Program: `C:\path\to\cloudflared.exe`
7. Arguments: `tunnel run permitpro-local`

## 🔧 **Step 10: Update Application CORS Settings**

Your application is already configured to accept requests from `permit.permitpro.icu`. The `docker-compose.yml` file has:

```yaml
CORS_ORIGIN: https://permit.permitpro.icu,http://localhost:3000
```

This allows both your Cloudflare domain and local development.

## 📝 **Quick Reference Commands**

```bash
# List all tunnels
cloudflared tunnel list

# View tunnel info
cloudflared tunnel info permitpro-local

# Delete a tunnel
cloudflared tunnel delete permitpro-local

# View tunnel logs
cloudflared tunnel run permitpro-local

# Check DNS record
dig permit.permitpro.icu
```

## 🆘 **Troubleshooting**

### **Issue: Tunnel won't start**
```bash
# Check if tunnel exists
cloudflared tunnel list

# Verify credentials
ls -la ~/.cloudflared/

# Check config file
cat ~/.cloudflared/config.yml
```

### **Issue: DNS not resolving**
```bash
# Check DNS record in Cloudflare Dashboard
# Make sure it's "Proxied" (orange cloud)

# Test DNS resolution
dig permit.permitpro.icu
nslookup permit.permitpro.icu
```

### **Issue: Connection refused**
```bash
# Make sure your app is running
docker-compose ps

# Test local connection
curl http://localhost:8000/api/permits

# Check if port 8000 is accessible
lsof -i :8000
```

### **Issue: CORS errors**
- Verify `CORS_ORIGIN` includes `https://permit.permitpro.icu`
- Check browser console for specific CORS error
- Make sure you're using HTTPS (Cloudflare automatically provides this)

## 🎉 **You're All Set!**

Your PermitPro application is now accessible at:
- **Local**: http://localhost:8000
- **Public**: https://permit.permitpro.icu

The tunnel will automatically:
- ✅ Provide free SSL/HTTPS
- ✅ Route traffic to your local server
- ✅ Work even if your IP changes
- ✅ No port forwarding needed

## 📚 **Additional Resources**

- [Cloudflare Tunnel Docs](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)
- [Cloudflare Tunnel GitHub](https://github.com/cloudflare/cloudflared)
- [Cloudflare Dashboard](https://dash.cloudflare.com/)

---

**Need help?** Check the troubleshooting section above or visit Cloudflare's community forums!
