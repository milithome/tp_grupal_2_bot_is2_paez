require 'telegram/bot'
require "#{File.dirname(__FILE__)}/sistema"
require "#{File.dirname(__FILE__)}/conector_api"

class Calificaciones
  PATRON_CALLBACK = /\Acalificar:(?<id_contenido>[PMS]\d+):(?<puntaje>[1-5])\z/
  MENSAJE_ERROR = 'No se pudo registrar la calificación. Intente nuevamente.'.freeze
  MENSAJE_YA_CALIFICO = 'Ya calificaste este contenido.'.freeze

  def self.procesar(bot, message)
    responder_callback(bot, message.id)
    datos = PATRON_CALLBACK.match(message.data)
    return if datos.nil?

    confirmar(bot, message, calificar(message, datos))
  rescue ErrorConexionApi, ErrorRespuestaApi
    enviar_error(bot, message)
  end

  def self.confirmar(bot, message, resultado)
    case resultado[:estado]
    when :calificacion_registrada
      bot.api.send_message(
        chat_id: message.message.chat.id,
        text: resultado[:mensaje]
      )
    when :contenido_ya_calificado
      bot.api.send_message(
        chat_id: message.message.chat.id,
        text: MENSAJE_YA_CALIFICO
      )
    else
      enviar_error(bot, message)
    end
  end

  def self.enviar_error(bot, message)
    bot.api.send_message(chat_id: message.message.chat.id, text: MENSAJE_ERROR)
  end

  def self.calificar(message, datos)
    sistema.calificar_contenido(
      chat_id: message.message.chat.id,
      id_contenido: datos[:id_contenido],
      calificacion: datos[:puntaje].to_i
    )
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
  end

  def self.responder_callback(bot, callback_query_id)
    bot.api.answer_callback_query(callback_query_id: callback_query_id)
  rescue Telegram::Bot::Exceptions::ResponseError
    nil
  end
end
