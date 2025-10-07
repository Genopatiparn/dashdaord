# Dashboard Application

A Flutter dashboard application that displays financial data from shops with real-time API integration.

## Features

- 📊 Real-time dashboard with revenue/expense tracking
- 🏪 Multi-shop financial data display
- 📱 Responsive card-based UI design
- 🔄 Auto-refresh data every few seconds
- 📈 Daily and annual financial summaries
- 🎯 Status indicators (On Target, Below Target, Poor/Abnormal)

## API Integration

- **Base URL**: `http://192.168.2.48:3000/api/dashboard`
- **Endpoints**:
  - `/daily-summary` - Get daily summary data
  - `/shops` - Get all shops with financial data

## Quick Start

1. Run the application:
   ```bash
   flutter run
   ```

2. Or use the batch file for clean run:
   ```bash
   run_clean.bat
   ```

## Project Structure

```
lib/
├── main.dart              # Entry point
├── models/
│   └── dashboard_models.dart    # Data models
├── services/
│   └── dashboard_service.dart   # API service
└── pages/
    └── dashboard_page_new.dart  # Main dashboard UI
```

## Requirements

- Flutter SDK
- API server running on `192.168.2.48:3000`
- Internet connection for API calls