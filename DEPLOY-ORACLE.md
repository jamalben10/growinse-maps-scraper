# Deploy the Google Maps Scraper on Oracle Cloud Always Free

The software is free and open source. Oracle Cloud's Always Free tier can run the Docker image 24/7
without a monthly bill. Oracle may ask for a card to verify the account; Always Free resources are not
charged.

## 1. Create the VM

1. Sign in to https://cloud.oracle.com and choose **Compute -> Instances -> Create instance**.
2. Name: `growinse-maps-scraper`.
3. Image: **Ubuntu 22.04** or **Ubuntu 24.04**.
4. Shape: **Ampere A1.Flex** with **4 OCPUs / 24 GB RAM** (the full Always Free allowance).
   - If A1 capacity is unavailable, try another availability domain or 2 OCPUs / 12 GB.
   - Do not use the AMD micro shape; Chromium needs more memory.
5. Boot volume: 50-100 GB.
6. Networking: assign a public IPv4 address.
7. Add your SSH public key, or let Oracle generate a key pair and download the private key.
8. Create the instance and copy its public IP.

## 2. Open port 8080

In the instance's VCN:

1. Open **Security lists -> Default Security List**.
2. Add an **Ingress rule**:
   - Source: `0.0.0.0/0`
   - IP protocol: `TCP`
   - Destination port range: `8080`

The engine also requires `X-API-Key`, so keep the key long and private.

## 3. Connect

```bash
chmod 600 /path/to/private-key
ssh -i /path/to/private-key ubuntu@<PUBLIC_IP>
```

## 4. Run the setup

```bash
curl -fsSL https://raw.githubusercontent.com/jamalben10/growinse-maps-scraper/main/deploy/oracle-setup.sh -o setup.sh
bash setup.sh
```

The script installs Docker, builds the image, starts the container with restart-on-boot, opens the
local firewall, and prints the URL plus the API key.

## 5. Connect Growinse

In AWS Amplify, add:

```env
GOOGLE_MAPS_SCRAPER_URL=http://<PUBLIC_IP>:8080
GOOGLE_MAPS_SCRAPER_API_KEY=<the key printed by the script>
```

Redeploy the Amplify app, then open **Leads -> Run scraper**.

## Verify

```bash
curl http://<PUBLIC_IP>:8080/api/v1/jobs -H "X-API-Key: <key>"
```

An empty JSON list means the engine is reachable.

## Notes

- This is HTTP on port 8080. The API key protects the endpoint, but for production add a domain and
  HTTPS reverse proxy (Caddy or Nginx).
- The first Docker build downloads Chromium and can take several minutes.
- Keep the VM's boot volume and Docker restart policy enabled so the scraper returns after a reboot.
