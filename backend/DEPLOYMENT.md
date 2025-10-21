# Zingo Backend Deployment Guide

Complete guide for deploying Zingo backend to a VPS.

## Prerequisites

- VPS with Ubuntu 20.04+ (2GB RAM minimum, 4GB recommended)
- Root or sudo access
- Domain name (optional but recommended)

## Step 1: Prepare VPS

### Update system
```bash
sudo apt update && sudo apt upgrade -y
```

### Install Docker
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

### Install Docker Compose
```bash
sudo apt install docker-compose -y
```

### Setup firewall
```bash
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 3478/tcp  # TURN server
sudo ufw allow 3478/udp  # TURN server
sudo ufw enable
```

## Step 2: Deploy Application

### Clone repository
```bash
git clone <your-repo-url>
cd backend
```

### Configure environment
```bash
cp .env.example .env
nano .env
```

**Important:** Change these values in `.env`:
- `JWT_SECRET` - Generate a strong random string
- `REFRESH_TOKEN_SECRET` - Generate another random string
- `MONGO_USER` and `MONGO_PASSWORD` - Set secure credentials
- `REDIS_PASSWORD` - Set a secure password
- `TURN_SERVER_URL` - Your VPS IP/domain
- Update all URLs to match your domain

### Start services
```bash
docker-compose -f docker-compose.prod.yml up -d
```

### Check logs
```bash
docker-compose -f docker-compose.prod.yml logs -f
```

## Step 3: Setup Nginx with SSL

### Install Certbot (for Let's Encrypt SSL)
```bash
sudo apt install certbot python3-certbot-nginx -y
```

### Get SSL certificate
```bash
sudo certbot certonly --standalone -d api.yourdomain.com
```

### Copy SSL certificates
```bash
sudo mkdir -p ssl
sudo cp /etc/letsencrypt/live/api.yourdomain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/api.yourdomain.com/privkey.pem ssl/key.pem
sudo chown -R $USER:$USER ssl/
```

### Configure Nginx
```bash
cp nginx.conf.example nginx.conf
nano nginx.conf
```

Update server names and uncomment HTTPS section.

### Restart services
```bash
docker-compose -f docker-compose.prod.yml restart
```

## Step 4: Setup Coturn (TURN/STUN Server)

### Install Coturn
```bash
sudo apt install coturn -y
```

### Configure Coturn
```bash
sudo nano /etc/turnserver.conf
```

Copy contents from `coturn/turnserver.conf.example` and update:
- Replace `YOUR_SERVER_PUBLIC_IP` with your VPS IP
- Update credentials
- Set realm to your domain

### Enable Coturn
```bash
sudo nano /etc/default/coturn
```

Uncomment: `TURNSERVER_ENABLED=1`

### Start Coturn
```bash
sudo systemctl start coturn
sudo systemctl enable coturn
```

### Test Coturn
```bash
sudo systemctl status coturn
```

## Step 5: Setup Automatic Backups

### Create backup script
```bash
nano backup.sh
```

```bash
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/root/backups"

# Backup MongoDB
docker exec zingo-mongodb mongodump --out /backups/mongo_$DATE

# Backup uploads
tar -czf $BACKUP_DIR/uploads_$DATE.tar.gz uploads/

# Keep only last 7 days
find $BACKUP_DIR -type f -mtime +7 -delete
```

```bash
chmod +x backup.sh
```

### Setup cron job
```bash
crontab -e
```

Add:
```
0 2 * * * /path/to/backup.sh
```

## Step 6: Monitoring and Maintenance

### Monitor logs
```bash
# Backend logs
docker logs -f zingo-backend

# MongoDB logs
docker logs -f zingo-mongodb

# Redis logs
docker logs -f zingo-redis

# Nginx logs
docker logs -f zingo-nginx
```

### Check resource usage
```bash
docker stats
```

### Update application
```bash
git pull
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d
```

### Restart services
```bash
docker-compose -f docker-compose.prod.yml restart
```

### Stop services
```bash
docker-compose -f docker-compose.prod.yml down
```

## Step 7: DNS Configuration

Point your domain to VPS IP:

```
A Record:  api.yourdomain.com  →  YOUR_VPS_IP
A Record:  ws.yourdomain.com   →  YOUR_VPS_IP
A Record:  media.yourdomain.com →  YOUR_VPS_IP
A Record:  turn.yourdomain.com  →  YOUR_VPS_IP
```

## Testing Endpoints

### Health check
```bash
curl https://api.yourdomain.com/health
```

### Register user
```bash
curl -X POST https://api.yourdomain.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+1234567890",
    "name": "Test User",
    "password": "password123"
  }'
```

### Test WebSocket
Use the Flutter app or a WebSocket testing tool to connect to:
```
wss://api.yourdomain.com
```

## Security Recommendations

1. **Change all default passwords** in `.env`
2. **Enable firewall** and only allow necessary ports
3. **Setup fail2ban** to prevent brute force attacks
4. **Enable SSL/TLS** for all connections
5. **Regular updates** of Docker images and system packages
6. **Monitor logs** for suspicious activity
7. **Setup automated backups**
8. **Use strong JWT secrets**
9. **Implement rate limiting** (already configured in Nginx)
10. **Regular security audits**

## Troubleshooting

### Backend won't start
```bash
docker logs zingo-backend
# Check .env configuration
# Verify MongoDB and Redis are running
```

### Can't connect to WebSocket
```bash
# Check firewall rules
sudo ufw status

# Check Nginx configuration
docker logs zingo-nginx

# Verify SSL certificates
```

### Database connection issues
```bash
# Check MongoDB
docker exec -it zingo-mongodb mongosh

# Check Redis
docker exec -it zingo-redis redis-cli ping
```

### High memory usage
```bash
# Check stats
docker stats

# Restart services
docker-compose -f docker-compose.prod.yml restart
```

## Performance Optimization

1. **Enable Redis caching** - Already configured
2. **Setup CDN** for media files
3. **Database indexing** - Already configured in models
4. **Nginx caching** - Configured for static files
5. **Compress responses** - Add gzip to Nginx
6. **Load balancing** - Use multiple backend instances if needed

## Support

For issues and questions:
- Check logs first
- Review configuration files
- Ensure all environment variables are set
- Verify network connectivity
- Check firewall rules

## Maintenance Schedule

- **Daily**: Check logs for errors
- **Weekly**: Review resource usage
- **Monthly**: Update Docker images and system packages
- **Quarterly**: Security audit and backup restore test
