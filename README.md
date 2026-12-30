# Kitchen Dashboard

A lightweight, self-hosted family calendar and weather dashboard
designed for Raspberry Pi.

![License](https://img.shields.io/badge/License-MIT-green.svg)
![Platform](https://img.shields.io/badge/Platform-Raspberry%20Pi-C51A4A?logo=raspberrypi)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?logo=javascript&logoColor=black)
![Python](https://img.shields.io/badge/Python-3-3776AB?logo=python&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-Debian-A81D33?logo=debian)
![Wayland](https://img.shields.io/badge/Display-Wayland-orange)

## Overview

Kitchen Dashboard transforms a Raspberry Pi and a standard monitor
into a centralized family information display.

Designed for kitchens, living rooms, and other shared spaces, it
provides an at-a-glance view of family calendars, local weather,
current time, and date through a clean, dark-themed interface.

The project prioritizes simplicity, low resource consumption,
privacy, and ease of deployment.

No database, Node.js installation, paid API subscription, or
complex backend is required.

## Features

- Multiple Google Calendar integrations
- Customizable calendar colors
- Configurable family name
- Real-time digital clock
- Automatic date updates
- Current weather powered by Open-Meteo
- Fahrenheit and Celsius support
- Configurable timezone and locale
- Dark-mode calendar display
- Automatic calendar and weather refresh
- Full-screen Chromium kiosk mode
- Automatic browser restart on exit
- Optional automatic startup at login
- Scheduled display power management
- Automated installation and removal scripts
- Local configuration excluded from version control

## Screenshot

![Kitchen Dashboard Preview](screenshots/dashboard_example.png)

## Hardware Requirements

- Raspberry Pi with a graphical desktop environment
- Compatible HDMI monitor or television
- MicroSD card with an installed operating system
- Internet connection
- Appropriate Raspberry Pi power supply

### Verified Environment

The dashboard has been used and its updated web interface
tested on the following environment:

| Component | Configuration |
|-----------|---------------|
| Raspberry Pi | Raspberry Pi 3 Model B Rev 1.2 |
| Architecture | ARM64 (aarch64) |
| Operating System | Debian 13 (Trixie) |
| Display Server | Wayland |
| Compositor | Labwc |
| Display Resolution | 1920x1080 |
| Refresh Rate | 60 Hz |
| Chromium | 153 |
| Python | 3.13 |
| Bash | 5.2 |

Other Raspberry Pi models may work but have not been
independently tested.

The installation and removal scripts have passed syntax
and dependency validation. A clean-system installation
test is still pending.

## Software Requirements

| Package | Purpose |
|---------|---------|
| chromium | Kiosk browser |
| python3 | Local HTTP server |
| curl | HTTP health checks |
| wlr-randr | Wayland display control |
| cron | Scheduled display management |
| labwc | Desktop compositor and autostart |
| bash | Shell automation |
| git | Repository management |
| util-linux | Process locking |

A working Wayland desktop session using Labwc is required
for the documented kiosk and display management features.

## Architecture

    Google Calendar       Open-Meteo API
          |                     |
          +----------+----------+
                     |
             Chromium Browser
                     |
              Kitchen Dashboard
                     |
            Local Python HTTP Server
                     |
                 Raspberry Pi
                     |
                 HDMI Display

The dashboard is served locally using Python's built-in
HTTP server and displayed through Chromium kiosk mode.

Calendar content is embedded directly from Google Calendar.
Weather information is retrieved from Open-Meteo.

The local web server binds to 127.0.0.1 by default.

## Installation

### 1. Install Git

    sudo apt update
    sudo apt install -y git

### 2. Clone the Repository

    git clone https://github.com/joseaortega1031/kitchen-dashboard.git
    cd kitchen-dashboard


### 3. Run the Installer

    chmod +x install.sh
    ./install.sh

Run the installer as your regular desktop user, not root.

The installer will:

- Check required software dependencies
- Install missing dependencies when necessary
- Create local configuration files
- Set script permissions
- Optionally configure automatic startup
- Optionally configure scheduled display control

If migrating from an existing kiosk installation, remove
or disable conflicting startup and cron entries first.

### 4. Configure the Dashboard

    nano config.js

Customize your family name, calendar IDs, timezone,
weather location, and display preferences.

### 5. Configure Kiosk Settings

    nano config/kiosk.env

Customize the browser, display output, startup delay,
and monitor power schedule.

If you change the display schedule, rerun the installer
and enable scheduled display control to update cron.

### 6. Launch the Dashboard

    bash scripts/calendar_kiosk.sh

Run this command from your desktop user session.

If automatic startup was enabled, the dashboard will
launch when the graphical desktop session starts.

## Google Calendar Configuration

Kitchen Dashboard uses Google Calendar's embedded calendar
interface rather than the Google Calendar API.

To locate your calendar ID:

1. Open Google Calendar.
2. Open Settings.
3. Select the calendar you want to display.
4. Locate the Integrate calendar section.
5. Copy the Calendar ID.
6. Add the ID to config.js.

Example calendar configuration:

    calendars: [
        {
            id: "your-email@gmail.com",
            color: "#4285F4"
        },
        {
            id: "your-calendar-id@group.calendar.google.com",
            color: "#FF0000"
        }
    ]

Private calendars may require authentication in Chromium.

Sign into the appropriate Google account before launching
kiosk mode. Embedded calendar access is subject to Google's
sharing, authentication, and browser cookie requirements.

Do not make private family calendars public simply to
display them on the dashboard.

## Dashboard Configuration

All personal dashboard settings are stored in config.js.

| Setting | Description |
|---------|-------------|
| familyName | Dashboard header text |
| timezone | IANA timezone |
| locale | Date and time formatting locale |
| weather.latitude | Weather location latitude |
| weather.longitude | Weather location longitude |
| weather.temperatureUnit | fahrenheit or celsius |
| weather.refreshMinutes | Weather refresh interval |
| calendar.mode | MONTH, WEEK, or AGENDA |
| calendar.refreshMinutes | Calendar refresh interval |
| calendar.darkMode | Enable calendar color inversion |
| calendar.calendars | Calendar IDs and colors |

## Kiosk Configuration

Hardware and automation settings are stored in config/kiosk.env.

| Variable | Default | Description |
|----------|---------|-------------|
| DASHBOARD_PORT | 8765 | Local HTTP server port |
| WAYLAND_DISPLAY | wayland-0 | Wayland display socket |
| DISPLAY_OUTPUT | HDMI-A-1 | Monitor output |
| DEVICE_SCALE_FACTOR | 1.5 | Chromium display scaling |
| DISABLE_GPU | true | Disable Chromium GPU acceleration |
| STARTUP_DELAY | 10 | Startup delay in seconds |
| RESTART_DELAY | 5 | Browser restart delay |
| SERVER_TIMEOUT | 60 | Server readiness timeout setting |
| SCREEN_ON_HOUR | 6 | Display on hour |
| SCREEN_ON_MINUTE | 0 | Display on minute |
| SCREEN_OFF_HOUR | 22 | Display off hour |
| SCREEN_OFF_MINUTE | 0 | Display off minute |

To identify available display outputs:

    wlr-randr

Run this from the active Wayland desktop session.

## Display Power Management

The default display schedule is:

| Action | Time |
|--------|------|
| Display on | 6:00 AM |
| Display off | 10:00 PM |

Scheduled tasks use the operating system's local timezone.

The display can also be controlled manually:

    bash scripts/screen-on.sh

    bash scripts/screen-off.sh

Display control requires a compatible Wayland compositor
and output. Actual monitor standby behavior depends on
the connected hardware.

## Automatic Recovery

The kiosk script monitors Chromium and attempts to restart
the browser if it exits.

A process lock prevents multiple instances of the updated
kiosk script from running simultaneously.

The local HTTP server is checked during startup.

## Logging

Runtime logs are stored outside the project directory.

Default log location:

    ~/.local/state/kitchen-dashboard/

View kiosk logs:

    tail -f ~/.local/state/kitchen-dashboard/kiosk.log

View display management logs:

    tail -f ~/.local/state/kitchen-dashboard/screen.log

## Development

The web dashboard can be tested without launching kiosk mode.

Create a local configuration if one does not already exist:

    cp -n config.example.js config.js

Start a development server:

    python3 -m http.server 8766 --bind 127.0.0.1

Open the following address in your browser:

    http://127.0.0.1:8766

Stop the development server with Ctrl+C.

## Validation

Check dependencies, shell scripts, and required files:

    ./install.sh --check

Validate shell script syntax:

    bash -n install.sh
    bash -n uninstall.sh

    for script in scripts/*.sh; do
        bash -n "$script"
    done

The installer check does not modify system configuration.

## Updating

From the project directory:

    git pull

Local configuration files are excluded from Git and
should not be overwritten by normal repository updates.

Review configuration templates after updating for
newly introduced settings.

Restart the dashboard to apply changes.

## Uninstallation

    ./uninstall.sh

The uninstaller removes managed autostart and cron entries.

It preserves:

- Project files
- Personal configuration
- Installed software packages
- Unrelated startup and scheduled tasks

An already running dashboard is not stopped automatically.

## Project Structure

    kitchen-dashboard/
    |-- index.html
    |-- config.example.js
    |-- config/
    |   `-- kiosk.env.example
    |-- scripts/
    |   |-- calendar_kiosk.sh
    |   |-- screen-on.sh
    |   `-- screen-off.sh
    |-- docs/
    |-- screenshots/
    |-- install.sh
    |-- uninstall.sh
    |-- .gitignore
    `-- README.md

Local-only files:

    config.js
    config/kiosk.env

## Privacy and Security

Personal configuration files are excluded from version control.

Never commit:

- Personal calendar IDs
- Private calendar URLs
- Authentication tokens
- Browser profiles
- API credentials
- Personal weather location settings
- Screenshots containing private family events

The HTTP server is intended for local use only.

The configuration file is accessible to clients that can
reach the local HTTP server. Do not expose the development
or kiosk server directly to the internet.

## Troubleshooting

### Calendar Does Not Display

- Verify the calendar ID.
- Confirm that the calendar is accessible to your Google account.
- Sign into Google Calendar using Chromium.
- Check browser cookie and authentication settings.

### Weather Does Not Load

- Verify your internet connection.
- Check the configured latitude and longitude.
- Confirm the configured timezone.
- Verify that Open-Meteo is reachable.

### Display Does Not Turn On or Off

- Run wlr-randr to identify the correct display output.
- Verify DISPLAY_OUTPUT in config/kiosk.env.
- Confirm the Wayland display socket.
- Verify that the cron service is running.

### Dashboard Does Not Launch

- Run ./install.sh --check.
- Review kiosk.log.
- Verify that a graphical Wayland session is active.
- Check whether another application is using the configured port.

## Roadmap

- Improved weather visualization
- Configurable dashboard themes
- Upcoming events panel
- Additional calendar providers
- Responsive display layouts
- Configurable widgets
- Automated installation testing
- Enhanced health monitoring

## Contributing

Suggestions, bug reports, and improvements are welcome.

Please open an issue or submit a pull request.

Do not include private calendar information in issue reports,
screenshots, or example configurations.

## Acknowledgments

- Raspberry Pi
- Google Calendar
- Open-Meteo
- Chromium
- Python
- Labwc
- wlr-randr

Weather data is provided by [Open-Meteo](https://open-meteo.com/).

This project is independently developed and is not affiliated
with Google or Raspberry Pi.

---

Built for families. Designed for simplicity.

## License

This project is licensed under the MIT License.
See the [LICENSE](LICENSE) file for details.
