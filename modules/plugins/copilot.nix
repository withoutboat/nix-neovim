{ ... }:

{
  plugins = {
    # GitHub Copilot Chat remains enabled. The inline copilot.lua plugin is
    # temporarily disabled while its package source/version is investigated.
    copilot-chat = {
      enable = true;
      settings = {
        window = {
          layout = "vertical";
          width = 0.4;
        };
        auto_insert_mode = false;
        show_help = true;
        question_header = "## User ";
        answer_header = "## Copilot ";
        error_header = "## Error ";
      };
    };
  };

  keymaps = [
    # CopilotChat keymaps
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>cc";
      action = "<cmd>CopilotChatToggle<CR>";
      options = {
        silent = true;
        desc = "CopilotChat toggle";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>ce";
      action = "<cmd>CopilotChatExplain<CR>";
      options = {
        silent = true;
        desc = "CopilotChat explain code";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>cr";
      action = "<cmd>CopilotChatReview<CR>";
      options = {
        silent = true;
        desc = "CopilotChat review code";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>cx";
      action = "<cmd>CopilotChatFix<CR>";
      options = {
        silent = true;
        desc = "CopilotChat fix bug";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>ct";
      action = "<cmd>CopilotChatTests<CR>";
      options = {
        silent = true;
        desc = "CopilotChat generate tests";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>cd";
      action = "<cmd>CopilotChatDocs<CR>";
      options = {
        silent = true;
        desc = "CopilotChat generate docs";
      };
    }
    {
      mode = "n";
      key = "<leader>cm";
      action = "<cmd>CopilotChatCommit<CR>";
      options = {
        silent = true;
        desc = "CopilotChat commit message";
      };
    }
    {
      mode = "n";
      key = "<leader>cq";
      action = "<cmd>CopilotChatReset<CR>";
      options = {
        silent = true;
        desc = "CopilotChat reset chat";
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>cp";
      action = "<cmd>CopilotChatPrompts<CR>";
      options = {
        silent = true;
        desc = "CopilotChat prompt actions";
      };
    }
  ];
}
