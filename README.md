# IoT Dog Bowl Monitoring System

## Overview
This project uses a Raspberry Pi 3B+ and a non-contact liquid sensor to monitor the water in a dog's bowl. It detects when water is present and tracks the number of refills.

## Technologies Used
- Raspberry Pi 3B+
- Python
- Flask
- SQLite
- HTTP and JSON
- GPIO

## How It Works
1. A sensor detects whether water is present in the bowl.
2. The Raspberry Pi reads the sensor data using Python.
3. The Pi sends the data to a Flask server over Wi-Fi.
4. Flask stores the readings in an SQLite database.
5. A web dashboard displays the water status, refill count, and reading history.

## Features
- Water presence detection
- Refill tracking
- Data storage
- Web-based dashboard
- Reading history

## Future Improvements
- Add HTTPS encryption.
- Automatically refresh the dashboard.
- Improve long-term data tracking.

