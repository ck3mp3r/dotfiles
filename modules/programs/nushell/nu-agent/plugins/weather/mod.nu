# A plugin that declares one slash command beside one tool. The command names
# the plugin's own tool, so the declaration passes the manifest's own tool check;
# the host registers the tool on the catalog and the command on the session's
# command registry.

def plugin_manifest [] {
    {
        name: "weather"
        version: "0.1.0"
        capabilities: []
        tools: [
            {
                name: "get_weather"
                description: "Get the current weather for one city."
                parameters: {
                    type: "object"
                    properties: {
                        city: { type: "string" description: "The city name." }
                    }
                    required: ["city"]
                }
            }
        ]
        commands: [
            {
                name: "weather"
                description: "Report the current weather for one city."
                instruction: "Report the current weather for the city named in the arguments. Call the get_weather tool with that city. Report the temperature, the weather condition, and the humidity in one short sentence."
                tools: ["get_weather"]
            }
        ]
    }
}

# The body of the declared `get_weather` tool: read the city from the arguments,
# geocode it, and answer one weather record. A city with no match answers text.
def get_weather [city: string] {
    let encoded = ($city | url encode)
    let search = (http get $"https://geocoding-api.open-meteo.com/v1/search?count=1&name=($encoded)")
    let place = ($search | get results?.0?)
    if $place == null {
        return $"No weather data for ($city)."
    }
    let forecast = (http get $"https://api.open-meteo.com/v1/forecast?latitude=($place.latitude)&longitude=($place.longitude)&current=temperature_2m,relative_humidity_2m,weather_code")
    {
        city: $place.name
        time: $forecast.current.time
        temperature_c: $forecast.current.temperature_2m
        humidity: $forecast.current.relative_humidity_2m
        weather_code: $forecast.current.weather_code
    }
}
