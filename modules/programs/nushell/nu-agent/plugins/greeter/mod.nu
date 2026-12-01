def plugin_manifest [] {
    {
        name: "greeter"
        version: "0.1.0"
        capabilities: ["tool" "on_agent_stopped"]
        tools: [
            {
                name: "greet"
                description: "Greet one person by name."
                parameters: {
                    type: "object"
                    properties: {
                        name: { type: "string" description: "The name to greet." }
                    }
                    required: ["name"]
                }
            }
        ]
    }
}

def greet [name: string] {
    $"hello, ($name)!"
}

def on_agent_stopped [context] {
    log info $"greeter stopped in ($context.cwd)"
}
