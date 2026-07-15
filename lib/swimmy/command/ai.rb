module Swimmy
  module Command
    class Ai < Swimmy::Command::Base
      command "ai" do |client, data, match|
        if match[:expression]&.strip == "reset"
          Swimmy::Service::Ollama.reset_context(data.user)
          client.say(channel: data.channel, text: "会話履歴をリセットしました．")
          next
        end

        client.say(channel: data.channel, text: "AI にメッセージを送信中...")
        response = begin
          Swimmy::Service::Ollama.ask(match[:expression])
        rescue => e
          "メッセージ送信中にエラーが発生しました: #{e.message}"
        end
        client.say(channel: data.channel, text: response)
      end

      help do
        title "ai"
        desc "AI にメッセージを送信します．"
        long_desc "ai <message>\n"
      end
    end
  end
end
