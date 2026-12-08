require "net/http"
require "json"
require "uri"

module Swimmy
  module Service
    class Ollama
      class Error < StandardError; end

      SYSTEM_PROMPT = <<~PROMPT.freeze
        MCP サーバ内の Tools を使用した場合は MCP サーバからの出力に変更を加えないでください．
      PROMPT

      def initialize(ollama_url, ollama_model)
        @ollama_url = ollama_url
        @ollama_model = ollama_model
      end

      def ask(prompt)
        raise ArgumentError, "質問を入力してください．" if prompt.to_s.strip.empty?

        body = {
          model: @ollama_model,
          messages: [
            { role: "system", content: SYSTEM_PROMPT },
            { role: "user", content: prompt }
          ],
          think: false,
          stream: false
        }

        uri = URI(@ollama_url)
        unless uri.is_a?(URI::HTTP) && uri.host
          raise Error, "OLLAMA_URL に HTTP または HTTPS の URL を設定してください．"
        end

        res = Net::HTTP.start(
          uri.host, uri.port,
          use_ssl: uri.scheme == "https",
          open_timeout: 5,
          read_timeout: 300
        ) do |http|
          req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json")
          req.body = JSON.generate(body)
          http.request(req)
        end

        unless res.is_a?(Net::HTTPSuccess)
          raise Error, "AI サービスへの問い合わせに失敗しました（HTTP #{res.code}）。"
        end

        data = JSON.parse(res.body)
        message = data["message"] if data.is_a?(Hash)
        answer = message["content"] if message.is_a?(Hash)
        unless answer.is_a?(String) && !answer.strip.empty?
          raise Error, "AI サービスからの応答に回答が含まれていません．"
        end

        answer
      rescue JSON::ParserError
        raise Error, "AI サービスから正しい JSON が返りませんでした．"
      rescue Net::OpenTimeout, Net::ReadTimeout
        raise Error, "AI サービスへの問い合わせがタイムアウトしました．"
      end
    end
  end
end
