# frozen_string_literal: true

module RecordingStudioAgents
  module Mcp
    # Counts a chat tool call in the MCP usage log. The tool output stays out of that row.
    module ChatToolLog
      module_function

      def record(name, result, started, grant, limited, arguments = {}) # rubocop:disable Metrics/ParameterLists
        return unless defined?(RecordingStudioMcp::UsageRecorder)

        RecordingStudioMcp::UsageRecorder.record!(
          usage_call(name, result, started, grant, limited, arguments)
        )
      end

      def usage_call(name, result, started, grant, limited, arguments = {}) # rubocop:disable Metrics/MethodLength,Metrics/ParameterLists
        failed = limited || ChatToolCall.error_result?(result)
        payload_arguments = arguments.is_a?(Hash) ? arguments : {}
        RecordingStudioMcp::UsageCall.new(
          request_payload: {
            "method" => "tools/call",
            "params" => { "name" => name.to_s, "arguments" => payload_arguments }
          },
          response_body: { "result" => { "isError" => failed } },
          status: limited ? 429 : 200,
          duration_ms: elapsed_ms(started),
          rate_limited: limited,
          api_client_id: grant&.api_client&.id,
          api_key: logged_api_key(grant),
          error_class: nil,
          captured_message: scrubbed_message(failed, result, payload_arguments)
        )
      end

      def logged_api_key(grant)
        return "public" if grant.nil?

        ChatToolCall.api_key(grant)
      end

      def scrubbed_message(failed, result, arguments)
        return unless failed

        text = ChatToolCall.result_text(result).presence
        return unless text
        return text unless defined?(RecordingStudioMcp::UsageScrub)

        RecordingStudioMcp::UsageScrub.message(text, arguments: arguments)
      end

      def elapsed_ms(started)
        ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round
      end
    end
  end
end
