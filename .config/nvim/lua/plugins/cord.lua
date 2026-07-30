return {
  'vyfor/cord.nvim',
  build = './build',
  event = 'VeryLazy',
  config = function()
    require('cord').setup({
      usercmds = true,
      timer = {
        interval = 1500,
        reset_on_idle = false,
        reset_on_change = false,
      },
      editor = {
        client = 'neovim',
        tooltip = 'The Superior Text Editor',
      },
      display = {
        show_time = true,
        show_repository = true,
        show_cursor_position = false,
      },
      idle = {
        enable = true,
        timeout = 300000,
        text = 'Idle',
      },
      text = {
        viewing = 'Viewing {}',
        editing = 'Editing {}',
        workspace = 'In {}',
      },
    })
  end
}
