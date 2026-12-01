def plugin_manifest [] {
    {
        name: "shell-out"
        version: "0.1.0"
        capabilities: ["tool"]
        tools: [
            {
                name: "run-command"
                description: "Run one shell command line."
                parameters: {
                    type: "object"
                    properties: {
                        command: { type: "string" description: "The command line to run." }
                    }
                    required: ["command"]
                }
            }
        ]
    }
}

def run-command [command: string] {
    exec $command
}
