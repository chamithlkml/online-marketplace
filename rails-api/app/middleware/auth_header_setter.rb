class AuthHeaderSetter
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)

    cookie_jar = ActionDispatch::Cookies::CookieJar.build(request, request.cookies)
    auth_token = cookie_jar.encrypted[:auth_token]

    if auth_token.present?
      env["HTTP_AUTHORIZATION"] = "Bearer #{auth_token}"
    end

    @app.call(env)
  end
end
