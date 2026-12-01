# Raised when a request is missing a required precondition (e.g. lock_version on update).
# ApiErrorHandling renders it as 428 Precondition Required.
class PreconditionRequiredError < StandardError; end
