require_relative './sistema'
require_relative './conector_api'

class Detalles
  PREFIJO_CALLBACK = 'detalles:'.freeze
  def self.texto(detalles)
    lineas = [
      "Título: #{detalles.fetch('titulo')}",
      "Género: #{detalles.fetch('genero')}",
      "Año: #{detalles.fetch('anio')}"
    ]

    agregar(lineas, 'Temporadas', detalles['temporadas'])
    agregar(lineas, 'Resumen (en inglés)', detalles['resumen'])
    agregar(lineas, 'Actores', detalles['actores'])
    agregar(lineas, 'Calificación', detalles['calificacion'])

    lineas.join("\n")
  end

  def self.agregar(lineas, etiqueta, valor)
    return if valor.nil? || valor.to_s.strip.empty?

    lineas << "#{etiqueta}: #{valor}"
  end

  def self.mostrar(bot, message)
    id_contenido = message.data.delete_prefix(PREFIJO_CALLBACK)
    detalles = sistema.obtener_detalles(id_contenido: id_contenido)

    bot.api.send_message(
      chat_id: message.message.chat.id,
      text: texto(detalles)
    )
  end

  def self.sistema
    Sistema.new(ConectorApi.new(api_url: ENV.fetch('API_URL'), token: ENV.fetch('TOKEN')))
  end

  private_class_method :agregar
end
