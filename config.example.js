const CONFIG = {
    // Dashboard title
    familyName: "Family Calendar",

    // Regional settings
    timezone: "America/New_York",
    locale: "en-US",

    // Weather settings
    weather: {
        latitude: 40.7128,
        longitude: -74.0060,
        temperatureUnit: "fahrenheit",
        refreshMinutes: 30
    },

    // Calendar settings
    calendar: {
        mode: "MONTH",
        refreshMinutes: 5,
        darkMode: true,

        calendars: [
            {
                id: "your-email@gmail.com",
                color: "#4285F4"
            },
            {
                id: "your-calendar-id@group.calendar.google.com",
                color: "#FF0000"
            },
            {
                id: "en.usa#holiday@group.v.calendar.google.com",
                color: "#0B8043"
            }
        ]
    }
};
