-- lua/plugins/ui/snacks-dashboard.lua

-- Plain file picker: opens the selected file, cwd unchanged.
local function pick_file(cwd, title)
  Snacks.picker.files {
    cwd = vim.fn.expand(cwd),
    title = title,
  }
end

-- Same search, but confirm cd's to the selection's location and opens oil there.
-- File selected -> its parent dir. Directory selected -> that dir.
local function pick_cd(cwd, title)
  Snacks.picker.files {
    cwd = vim.fn.expand(cwd),
    title = title,
    args = { '--type', 'd', '--type', 'f' }, -- include dirs so you can pick a folder directly
    confirm = function(picker, item)
      picker:close()
      if not item then
        return
      end
      local path = Snacks.picker.util.path(item)
      local dir = vim.fn.isdirectory(path) == 1 and path or vim.fn.fnamemodify(path, ':h')
      vim.cmd.cd(vim.fn.fnameescape(dir))
      vim.notify('cwd: ' .. vim.fn.getcwd(), vim.log.levels.INFO)
      -- Opens whatever handles directory buffers (oil, netrw, etc.)
      vim.schedule(function()
        vim.cmd.edit '.'
      end)
    end,
  }
end

---@type LazySpec
return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,

  opts = {
    dashboard = {
      enabled = true,

      preset = {
        header = [[                                               
                 #####  ######                 
                ######  ########               
              ########  ##########             
            ##########  ############           
          ############  ##############         
        ############      ##############       
      #############         #############      
    #############             #############    
   ############                 #############  
                                #############  
                              #############    
           ##               #############   ## 
         ####              #############  #### 
       ######            #############  ###### 
     ########           ############  ######## 
   ##########           ##########   ######### 
 ############           ########   ########### 
 ##########             ######   ############  
 ########                ###   ############    
 #######                 #   ############      
 #####                     #############       
 ###                     #############         
 #                       ###########           
                         #########             
                         #######               
                         #####                 
                         ###                   
                         #                     
                                               ]],

        keys = {
          {
            icon = '🗂️',
            key = 'p',
            desc = '[⇧] Projects',
            action = function()
              pick_file('~/code/', 'Search Project Files')
            end,
          },
          {
            icon = '📁',
            key = 'P',
            desc = 'Projects (cd)',
            action = function()
              pick_cd('~/code/', 'Search Projects (cd)')
            end,
            hidden = true,
          },
          {
            icon = '📓',
            key = 'n',
            desc = '[⇧] Notes',
            action = function()
              pick_file('~/notes/', 'Search Note Files')
            end,
          },
          {
            icon = '📄',
            key = 'N',
            desc = 'Notes (cd)',
            action = function()
              pick_cd('~/notes/', 'Search Notes (cd)')
            end,
            hidden = true,
          },
          {
            icon = '💾',
            key = 's',
            desc = '[⇧] Sessions',
            action = function()
              require('mini.sessions').read()
            end,
          },
          {
            icon = '📂',
            key = 'S',
            desc = 'Pick Session',
            action = function()
              require('mini.sessions').select()
            end,
            hidden = true,
          },
          {
            icon = '📝',
            key = 'e',
            desc = '[ ] New File',
            action = ':enew',
          },
          {
            icon = '🕒',
            key = 'r',
            desc = '[ ] Recent Files',
            action = ":lua Snacks.dashboard.pick('oldfiles')",
          },
          {
            icon = '🔍',
            key = 'f',
            desc = '[ ] Find File',
            action = ":lua Snacks.dashboard.pick('files')",
          },
          {
            icon = '📖',
            key = 'o',
            desc = '[ ] Oracle',
            action = function()
              Snacks.picker.grep {
                cwd = vim.fn.expand '~/notes/',
                title = 'Oracle (grep notes)',
              }
            end,
          },
          {
            icon = '󰒲 ',
            key = 'L',
            desc = '[ ] Lazy',
            action = ':Lazy',
          },
          {
            icon = '⚙️',
            key = 'c',
            desc = '[ ] Config',
            action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
          },
          {
            icon = '🚪',
            key = 'q',
            desc = '[ ] Quit',
            action = ':qa',
          },
        },
      },

      sections = {
        { section = 'header' },
        { section = 'keys', gap = 1, padding = 1 },
        { section = 'recent_files', indent = 2, padding = 1 },
        { section = 'startup' },
      },
    },
  },
}
