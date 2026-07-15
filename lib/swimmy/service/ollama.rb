module Swimmy
  module Service
    class Ollama
      require 'net/http'
      require 'json'

      @context = {}

      # このあたり (uri などの環境変数) は Ollama インスタンス作成時に渡すようにする
      def self.ask(prompt)
        uri  = URI('http://localhost:11434/api/generate')
        body = {
          model:  "llama3.1:8b",
          prompt: prompt,
          stream: false,
          context: @context
      }.compact

        Net::HTTP.start(uri.host, uri.port, read_timeout: 120) do |http|
          req      = Net::HTTP::Post.new(uri, 'Content-Type' => 'application/json')
          req.body = body.to_json

          res  = http.request(req)
          data = JSON.parse(res.body)

          @context = data['context']
          data['response']
        end
      end

      def self.reset_context
        @context.delete
      end
    end
  end
end
