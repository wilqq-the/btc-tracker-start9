# BTC Tracker - Installation Instructions

## First Time Setup

1. **Install the Service**
   - Click "Install" in the Start9 UI
   - Wait for the service to download and install
   - The service will start automatically

2. **Access the Web UI**
   - Once the service shows as **Running**, click **Launch UI**
   - Or open the URL shown under the Interfaces section

3. **Create Your First Account**
   - On first launch you will be prompted to create an admin account
   - Enter your email address and choose a secure password
   - The first registered user is automatically the admin

## Authentication

- **Email / Password** — primary login method
- **PIN** — optional quick-access PIN (set in Profile settings)
- **2FA** — optional TOTP two-factor authentication (set in Profile settings)

## Database

The SQLite database is automatically stored in the persistent data volume:

- File: `/app/data/bitcoin-tracker.db`
- No manual setup required — migrations run on every start

## Backup & Restore

Use Start9's built-in backup system. The entire `/app/data` directory is included:

- `bitcoin-tracker.db` — all transactions and settings
- `uploads/` — user avatars and uploaded files
- `.nextauth_secret` — authentication secret (required for session continuity)

## Features

### Portfolio Tracking

- **Import Transactions** — CSV upload from Binance, Coinbase, Kraken, etc.
- **Manual Entry** — add buys, sells, and transfers by hand
- **Live Prices** — Bitcoin price refreshes automatically
- **Multi-Currency** — USD, EUR, GBP, PLN, or custom currencies

### Analytics

- Realtime P&L (profit/loss) calculations
- Interactive price charts with transaction markers
- DCA performance analysis
- Monthly accumulation summaries

### Planning Tools

- Savings goals with BTC target tracking
- DCA calculator with historical backtesting
- Recurring transaction logging

### Dashboard

- Drag & drop widget layout
- Show/hide individual widgets
- Charts, portfolio overview, transaction list, goals, and more

## Multi-User Support

- The first registered user becomes admin automatically
- Admins can create and manage additional users
- Each user has their own private portfolio
- Price data and exchange rates are shared across users

## Troubleshooting

### Service Will Not Start

1. Check the service logs in the Start9 UI
2. Verify the health check endpoint is reachable: `/api/health`
3. Ensure the data volume has correct permissions
4. Restart the service from the Start9 UI

### Cannot Access Web UI

1. Confirm the service status shows **Running** (green)
2. Wait for the health check to pass (up to 40 seconds on first boot)
3. Try the Tor address if LAN access fails

### Price Updates Not Working

1. Open **Settings → Price Data** in the app
2. Verify the background price service is running
3. The service fetches prices from Yahoo Finance — internet access is required

### Database Issues

1. Migrations run automatically on each startup
2. If a migration fails, check the service logs
3. Restore from a Start9 backup if data is corrupted

## Support

- **GitHub Issues**: https://github.com/wilqq-the/BTC-Tracker/issues
- **Discord**: https://discord.gg/cmACNxcDqq

## Privacy

- 100% self-hosted — all data stays on your Start9 node
- No external analytics or telemetry
- Accessible over Tor for enhanced privacy
