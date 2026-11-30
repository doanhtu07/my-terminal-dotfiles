-- Rex configuration. One action per commands/ module, shared helpers in lib/.
require("commands.new_tab_after")
require("commands.running_blocks")
require("commands.open_in_vscode")
require("commands.copy_block_path")
require("commands.copy_block_id")
require("commands.block_actions")

rex.unbind("cmd+t", "client.tab.new")

rex.bind("cmd+t", "new_tab_after")
rex.bind("alt+cmd+r", "running_blocks")
rex.bind("alt+cmd+o", "open_in_vscode")
rex.bind("alt+cmd+c", "copy_block_path")
rex.bind("alt+cmd+i", "copy_block_id")
rex.bind("alt+cmd+b", "block_actions")
