module JwtCookieAuth
  extend ActiveSupport::Concern

  private

  def set_auth_cookie
    token = request.env["warden-jwt_auth.token"]

    cookies.encrypted[:auth_token] = {
      value: token,
      expires: 1.day.from_now,
      httponly: true,
      secure: Rails.env.production?,
      same_site: :strict
    }
  end

  def clear_auth_cookie
    cookies.delete :auth_token
  end

  def serialize_resource(resource)
    "#{resource.class.name}Resource".constantize.new(resource).serialize
  end
end
