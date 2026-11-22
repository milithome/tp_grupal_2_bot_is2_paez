require 'faraday'

class MiddlewareAutenticacionApi < Faraday::Middleware
  def on_complete(env)
    return unless env.status == 401

    raise ErrorAutorizacionApi, 'Token invalido'
  end
end
