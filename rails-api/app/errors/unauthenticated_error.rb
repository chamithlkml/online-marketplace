# Raised when an endpoint needs a signed-in user and nobody is signed in.
# ApiErrorHandling renders it as 401 Unauthorized.
class UnauthenticatedError < StandardError
  def initialize(msg = "You need to sign in or sign up before continuing.")
    super
  end
end
