import Foundation

struct HelpContent {
    static let markdown = """
**Available commands:**

`help` - Shows this help message.

`info` - Displays application information.

`ls` - Lists all tasks.

`add <task> [-d <date>]` - Adds a task. Use -d flag for an optional due date (YYYYMMDD).

`rm <id>` - Deletes a task by ID. Lists matches for ambiguous partial IDs.

`search <query>` - Searches for tasks containing the query.

`theme list` - Lists available themes.

`theme set <name>` - Sets the active theme.

`clear` - Clears the command history from the screen.

`exit` - Exits the task application.
"""
}
