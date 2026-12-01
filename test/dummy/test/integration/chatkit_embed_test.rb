# frozen_string_literal: true

require "test_helper"
require "devise/test/integration_helpers"

class ChatkitEmbedTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "embed-#{SecureRandom.hex(4)}@example.com", password: "Password") { |user| user.skip_confirmation! }
    sign_in @user
    @configuration = RecordingStudioAgents.configuration
    @previous_domain_key = @configuration.chatkit_domain_key
    @previous_chatkit_options = @configuration.chatkit_options
    @previous_provider = @configuration.provider
    @ai = RecordingStudioAI.configuration
    @previous_api_key = @ai.openai_api_key
    @previous_client = @ai.openai_client
    @previous_gemini_key = @ai.gemini_api_key
    @previous_gemini_client = @ai.gemini_client
    @configuration.chatkit_domain_key = nil
    @configuration.provider = "openai"
    @ai.openai_api_key = nil
    @ai.openai_client = nil
  end

  teardown do
    @configuration.chatkit_domain_key = @previous_domain_key
    @configuration.chatkit_options = @previous_chatkit_options
    @configuration.provider = @previous_provider
    @ai.openai_api_key = @previous_api_key
    @ai.openai_client = @previous_client
    @ai.gemini_api_key = @previous_gemini_key
    @ai.gemini_client = @previous_gemini_client
  end

  test "the setup notice renders from locale keys" do
    openai_sample = %(config.openai_api_key = Rails.application.credentials.dig(:openai, :api_key) || ENV.fetch("OPENAI_API_KEY", nil))
    domain_sample = %(config.chatkit_domain_key = ENV.fetch("CHATKIT_DOMAIN_KEY", nil))

    I18n.with_locale(:fr) do
      get agent_chat_path

      assert_response :success
      assert_includes response.body, "Configuration de ChatKit"
      assert_includes response.body, "OpenAI API key — non défini"
      assert_includes response.body, "Clé de domaine ChatKit — non défini"
      assert_includes response.body, "<code>config.openai_api_key</code>"
      assert_includes response.body, "<code>OPENAI_API_KEY</code>"
      assert_includes response.body, "<code>openai.api_key</code>"
      assert_includes response.body, "<code>config/initializers/recording_studio_ai.rb</code>"
      assert_includes response.body, "<code>CHATKIT_DOMAIN_KEY</code>"
      assert_includes response.body, "<code>config/initializers/recording_studio_agents.rb</code>"
      assert_includes response.body, openai_sample
      assert_includes response.body, domain_sample
      assert_includes response.body, "https://platform.openai.com/settings/organization/security/domain-allowlist"
      assert_includes response.body, "liste des domaines OpenAI autorisés"
      refute_includes response.body, "ChatKit setup"
      refute_includes response.body, "ChatKit domain key"
      refute_includes response.body, "— not set"
      refute_includes response.body, "— set"

      @configuration.chatkit_domain_key = "domain_pk_test"
      get agent_chat_path

      assert_includes response.body, "OpenAI API key — non défini"
      assert_includes response.body, "Clé de domaine ChatKit — défini"

      @configuration.provider = "gemini"
      @ai.gemini_api_key = "gem-test"
      get agent_chat_path

      assert_includes response.body, "Agent hébergé — indisponible"
      assert_includes response.body, "cette page ne peut donc pas ouvrir de discussion"
      refute_includes response.body, "Hosted agent"
      refute_includes response.body, "OpenAI API key"
    end
  end

  test "an unconfigured page explains both keys and does not mount a chat" do
    get agent_chat_path

    assert_response :success
    assert_includes response.body, "ChatKit setup"
    assert_includes response.body, "OpenAI API key — not set"
    assert_includes response.body, "OPENAI_API_KEY"
    assert_includes response.body, "config/initializers/recording_studio_ai.rb"
    assert_includes response.body, "ChatKit domain key — not set"
    assert_includes response.body, "CHATKIT_DOMAIN_KEY"
    assert_includes response.body, "https://platform.openai.com/settings/organization/security/domain-allowlist"
    assert_select "openai-chatkit", count: 0
    refute_includes response.body, "cdn.platform.openai.com/deployments/chatkit/chatkit.js"
    refute_includes response.body, "data-composer"
  end

  test "a domain key alone still shows the setup notice" do
    @configuration.chatkit_domain_key = "domain_pk_test"

    get agent_chat_path

    assert_includes response.body, "OpenAI API key — not set"
    assert_includes response.body, "ChatKit domain key — set"
    assert_select "openai-chatkit", count: 0
  end

  test "a gemini provider reports that a hosted agent is unsupported" do
    @configuration.provider = "gemini"
    @ai.gemini_api_key = "gem-test"
    @configuration.chatkit_domain_key = "domain_pk_test"

    get agent_chat_path

    assert_response :success
    assert_includes response.body, "Hosted agent — not available"
    assert_includes response.body, "no hosted-agent model"
    assert_includes response.body, "ChatKit domain key — set"
    refute_includes response.body, "OpenAI API key"
    refute_includes response.body, "Gemini API key"
    refute_includes response.body, "config.gemini_api_key"
    assert_select "openai-chatkit", count: 0
  end

  test "an unknown provider uses a generic setup message" do
    @configuration.provider = " made-up "
    @configuration.chatkit_domain_key = "domain_pk_test"

    get agent_chat_path

    assert_response :success
    assert_includes response.body, "Hosted agent — not available"
    refute_includes response.body, "Made Up API key"
    refute_includes response.body, "config.made_up_api_key"
    refute_includes response.body, "config.made-up_api_key"
    assert_select "openai-chatkit", count: 0
  end

  test "a configured page mounts the official component against this endpoint" do
    @configuration.chatkit_domain_key = "domain_pk_test"
    @ai.openai_api_key = "sk-test"

    get agent_chat_path

    assert_response :success
    assert_select "openai-chatkit", count: 1
    assert_includes response.body, "h-[min(40rem,calc(100dvh-16rem))]"
    assert_includes response.body, "overflow-hidden rounded-[var(--card-radius)]"
    refute_includes response.body, "style=\"height:"
    css = Rails.root.join("app/assets/builds/tailwind.css").read
    assert_match(/min\(40rem,\s*(?:calc\(\s*)?100dvh\s*-\s*16rem\)/, css)
    assert_includes response.body, "https://cdn.platform.openai.com/deployments/chatkit/chatkit.js"
    assert_select "script[src*='recording_studio_agents/chatkit']", count: 1
    frame = chatkit_frame
    assert_equal "/recording_studio_agents/chatkit", frame["data-endpoint"]
    assert_equal "domain_pk_test", frame["data-domain-key"]
    assert_equal({}, frame_options(frame))
    assert_includes chatkit_asset_source, "X-CSRF-Token"
    assert_includes chatkit_asset_source, 'credentials: "same-origin"'
    assert_includes chatkit_asset_source, "chatOptions.api ="
    refute_includes response.body, "const domainKey"
    refute_includes response.body, "page_recording_id"
    refute_includes response.body, "Create a PressKit."
    refute_includes response.body, "ChatKit setup"
    refute_includes response.body, "sk-test"
    refute_includes response.body, "data-composer"
  end

  test "a setup notice does not call chatkit_options" do
    @configuration.chatkit_options = lambda { raise "chatkit options were called" }

    get agent_chat_path

    assert_response :success
    assert_includes response.body, "ChatKit setup"
    assert_select "openai-chatkit", count: 0
  end

  test "the frame passes the endpoint and domain key as data attributes" do
    domain_key = %(domain_pk_"&<\u2028)
    @configuration.chatkit_domain_key = domain_key
    @configuration.chatkit_options = { startScreen: { greeting: %(Say "hi" & <) } }
    @ai.openai_api_key = "sk-test"

    get agent_chat_path

    assert_response :success
    frame = chatkit_frame
    refute_includes response.body, "const domainKey"
    assert_equal "/recording_studio_agents/chatkit", frame["data-endpoint"]
    assert_equal domain_key, frame["data-domain-key"]
    assert_equal %(Say "hi" & <), frame_options(frame).dig("startScreen", "greeting")
  end

  test "a missing press kit page shows a seed notice instead of the workspace chat" do
    @configuration.chatkit_domain_key = "domain_pk_test"
    @ai.openai_api_key = "sk-test"
    root = RecordingStudio.create_root_recording!(Workspace.create!(name: "Empty #{SecureRandom.hex(4)}"), actor: @user)
    previous_root = @configuration.request_root
    @configuration.request_root = ->(*) { root }

    get page_agent_chat_path

    assert_response :success
    assert_includes response.body, "Run bin/rails db:seed"
    assert_select "openai-chatkit", count: 0
    refute_includes response.body, "page_recording_id"
  ensure
    @configuration.request_root = previous_root
  end

  test "a page declaration scopes the endpoint and sends its start screen" do
    @configuration.chatkit_domain_key = "domain_pk_test"
    @ai.openai_api_key = "sk-test"
    @configuration.chatkit_options = lambda do |_controller, purpose|
      {
        disclaimer: { text: "Config #{purpose}" },
        composer: { placeholder: "From config" },
        api: { url: "https://evil.example/chatkit" }
      }
    end
    root = RecordingStudio.create_root_recording!(Workspace.create!(name: "Embed #{SecureRandom.hex(4)}"), actor: @user)
    root.record(Page, actor: @user) { |page| page.title = "Press kit" }
    previous_root = @configuration.request_root
    @configuration.request_root = ->(*) { root }

    get page_agent_chat_path

    assert_response :success
    options = frame_options(chatkit_frame)
    assert_includes response.body, "page_recording_id="
    assert_equal "Create a PressKit.", options.dig("startScreen", "prompts", 0, "label")
    assert_equal "Create a PressKit.", options.dig("startScreen", "prompts", 0, "prompt")
    assert_equal "Show me an example of a PressKit", options.dig("startScreen", "prompts", 1, "label")
    assert_equal "Show me an example of a PressKit", options.dig("startScreen", "prompts", 1, "prompt")
    assert_equal "What should we make for this page?", options.dig("startScreen", "greeting")
    assert_equal "Ask about this page", options.dig("composer", "placeholder")
    assert_equal true, options.dig("history", "showDelete")
    assert_equal true, options.dig("history", "showRename")
    assert_equal "light", options.dig("theme", "colorScheme")
    assert_nil options["initialThread"]
    assert_equal "Config agent_chat", options.dig("disclaimer", "text")
    refute options.key?("api")
    assert_includes chatkit_asset_source, "chatOptions.api ="
    refute_includes response.body, "https://evil.example/chatkit"
    refute_includes response.body, "From config"
  ensure
    @configuration.request_root = previous_root if previous_root
  end

  private

  def chatkit_frame
    frame = css_select("openai-chatkit").first
    assert frame, "expected an openai-chatkit element"
    frame
  end

  def frame_options(frame)
    JSON.parse(frame["data-options"])
  end

  def chatkit_asset_source
    File.read(File.expand_path("../../../../app/assets/javascripts/recording_studio_agents/chatkit.js", __dir__))
  end
end
