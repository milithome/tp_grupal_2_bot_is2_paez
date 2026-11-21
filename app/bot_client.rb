require 'telegram/bot'
require "#{File.dirname(__FILE__)}/../app/routes"
require 'semantic_logger'

class BotClient
  ERROR_AUTH = 'Error al conectar con servidor.'.freeze

  def initialize(token = ENV['TELEGRAM_TOKEN'], log_level = ENV['LOG_LEVEL'] || 'error', log_url = ENV['LOG_URL'])
    @token = token
    @username = ENV['TELEGRAM_USERNAME']
    SemanticLogger.default_level = log_level.to_sym
    SemanticLogger.add_appender(
      io: $stdout
    )
    unless log_url.nil? || log_url.empty?
      SemanticLogger.add_appender(
        appender: :http,
        url: log_url,
        application: 'bot',
        header: {
          'Authorization' => "Bearer #{ENV['LOG_TOKEN']}",
          'Content-Type' => 'application/x-ndjson'
        }
      )
    end
    @logger = SemanticLogger['BotClient']
  end

  def start
    @logger.info "Starting bot at version:#{Version.current}"
    @logger.info "username is #{@username}"
    @logger.info "token is #{@token}"
    run_client do |bot|
      bot.listen do |message|
        correlation_id = generate_correlation_id(message)
        Thread.current[:cid] = correlation_id
        SemanticLogger.tagged(correlation_id) do
          handle_message(message, bot)
        end
      end
    rescue StandardError => e
      @logger.fatal e.message
    end
  end

  def run_once
    run_client do |bot|
      bot.fetch_updates { |message| handle_message(message, bot) }
    end
  end

  private

  def run_client(&block)
    Telegram::Bot::Client.run(@token, logger: @logger) { |bot| block.call bot }
  end

  def handle_message(message, bot)
    @logger.debug "From: @#{message.from.username}, message: #{message.inspect}"

    Routes.new.handle(bot, message)
  rescue Telegram::Bot::Exceptions::ResponseError => e
    @logger.warn("Telegram rechazó una actualización: #{e.message}")
  rescue ErrorAutorizacionApi => e
    @logger.error("API rechazó el token: #{e.message}")
    enviar_error_autorizacion(bot, message)
  rescue ErrorConexionApi, ErrorRespuestaApi => e
    @logger.error("Error al comunicarse con la API: #{e.message}")
  rescue StandardError => e
    @logger.error(
      "Error procesando actualización: #{e.class}: #{e.message}"
    )
  end

  def enviar_error_autorizacion(bot, message)
    bot.api.send_message(chat_id: chat_id_de(message), text: ERROR_AUTH)
  rescue Telegram::Bot::Exceptions::ResponseError
    nil
  end

  def chat_id_de(message)
    case message
    when Telegram::Bot::Types::CallbackQuery
      message.message.chat.id
    else
      message.chat.id
    end
  end

  def generate_correlation_id(message)
    case message
    when Telegram::Bot::Types::Message
      "cid:#{message.chat.id}-#{message.message_id}"

    when Telegram::Bot::Types::CallbackQuery
      if message.message
        "cid:#{message.message.chat.id}-#{message.message.message_id}"
      else
        "cid:callback-#{message.id}"
      end

    else
      "cid:unknown-#{message.object_id}"
    end
  end
end
