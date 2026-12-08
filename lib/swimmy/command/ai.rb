module Swimmy
  module Command
    class Ai < Swimmy::Command::Base
      command "ai" do |client, data, match|
        prompt = match[:expression].to_s.strip
        if prompt.empty?
          client.say(channel: data.channel, text: "使い方: ai <message>")
          next
        end

        ollama = Swimmy::Service::Ollama.new(ENV["OLLAMA_URL"], ENV["OLLAMA_MODEL"])

        client.say(channel: data.channel, text: "AI にメッセージを送信中...")
        response = begin
          ollama.ask(prompt)
        rescue StandardError => e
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
