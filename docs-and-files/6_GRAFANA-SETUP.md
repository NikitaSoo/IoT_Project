# 6. Grafana Setup

## Purpose

Install Grafana and create a simple dashboard that can later display MQTT sensor data.

At this stage, simulated data is used because ESP32 hardware is not yet available.


## Requirements

Complete steps 1-5 before continuing, also ensure Docker Desktop is running before starting Grafana.


## Create Grafana Configuration

Create the file:

```text
dashboard/docker-compose.yml
```

Add the following configuration:

```yaml
services:
  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    restart: unless-stopped

    ports:
      - "3000:3000"

    volumes:
      - grafana-data:/var/lib/grafana

volumes:
  grafana-data:
```

## Start Grafana

From the project root:

```powershell
docker compose -f dashboard/docker-compose.yml up -d
```

Verify that the container is running:

```powershell
docker ps
```

Expected result:

```text
grafana
Up
```

## Open Grafana

Open a browser and visit:

```text
http://localhost:3000
```

Default login:

```text
Username: admin
Password: admin
```

Grafana will ask you to create a new password on first login.


## Create Your First Dashboard

After logging in:

```text
Dashboards
→ New Dashboard
→ Add Panel (+)
```

A new panel will appear on the dashboard.


## Create a Visualization

Inside the panel:

```text
Configure Visualization
```

Choose a visualization type.

Recommended options:

```text
Time Series
Gauge
Stat
Bar Chart
Table
```

For a first test, select whatever you feel comfortable, for example:

```text
Time Series
```

Expected result:

```text
A graph is displayed in the panel.
```

## Customize the Dashboard

Rename the panel title:

```text
Temperature Sensor
```

or

```text
IoT Test Data
```

Experiment with different visualizations:

```text
Time Series     → Sensor history
Gauge           → Temperature display
Stat            → Latest reading
Bar Chart       → Value comparison
Table           → Raw data view
```

## Save Dashboard

Click:

```text
Save
```

in the top-right corner.

Enter a dashboard name:

```text
IoT Sensor Dashboard
```

Expected result:

```text
Dashboard successfully saved.
```

## Topics explored:

- Dashboard creation
- Panels
- Visualization types
- Dashboard layouts
- Live visualization updates

These components will later display MQTT sensor data from ESP32 devices.


## Troubleshooting

### Cannot Access Grafana

Verify the container is running:

```powershell
docker ps
```

Restart Grafana:

```powershell
docker compose -f dashboard/docker-compose.yml restart
```

---

### Port 3000 Already In Use

Check what is using the port:

```powershell
netstat -ano | findstr :3000
```

Either stop the conflicting application or change the port in:

```text
dashboard/docker-compose.yml
```

## It would look similar to this:

![Grafana Dashboard Example](grafana.png)