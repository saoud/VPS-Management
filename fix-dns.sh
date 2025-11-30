#!/bin/bash
# fix-dns.sh - Permanently set DNS to Quad9 on Debian/Ubuntu

# 1. Check for Root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Please run as root (e.g. sudo bash fix-dns.sh)"
  exit 1
fi

echo "🔧 Starting DNS Fixer..."

# 2. Unlock /etc/resolv.conf (if locked previously)
if lsattr /etc/resolv.conf 2>/dev/null | grep -q "i"; then
    echo "🔓 Removing immutable lock..."
    chattr -i /etc/resolv.conf
fi

# 3. Force temp DNS (to ensure apt works during install)
echo "nameserver 9.9.9.9" > /etc/resolv.conf

# 4. Install resolvconf
if ! command -v resolvconf &> /dev/null; then
    echo "📦 Installing resolvconf..."
    apt-get update && apt-get install resolvconf -y
fi

# 5. Enable the service
echo "🚀 Enabling service..."
systemctl enable resolvconf
systemctl start resolvconf

# 6. Configure the Permanent Head File
echo "📝 Setting Quad9 (9.9.9.9, 149.112.112.112)..."
cat <<EOF > /etc/resolvconf/resolv.conf.d/head
# Custom Static DNS
nameserver 9.9.9.9
nameserver 149.112.112.112
EOF

# 7. Apply Changes
echo "🔄 Regenerating config..."
resolvconf -u

# 8. Verify
if grep -q "149.112.112.112" /etc/resolv.conf; then
    echo "✅ Success! DNS is permanent."
else
    echo "❌ Verification failed. Check /etc/resolv.conf manually."
fi