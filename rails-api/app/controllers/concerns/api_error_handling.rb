module ApiErrorHandling
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordInvalid do |e|
      render json: { errors: e.record.errors.full_messages }, status: :unprocessable_content
    end

    rescue_from ActiveRecord::RecordNotFound do |e|
      render json: { errors: [ e.message ] }, status: :not_found
    end

    rescue_from ActionController::ParameterMissing do |e|
      render json: { errors: [ e.message ] }, status: :bad_request
    end

    rescue_from Pundit::NotAuthorizedError do
      render json: { errors: [ "You are not authorized to perform this action." ] }, status: :forbidden
    end

    rescue_from ActiveRecord::RecordNotDestroyed do |e|
      render json: { errors: e.record.errors.full_messages || [ e.message ] }, status: :unprocessable_content
    end

    rescue_from ArgumentError do |e|
      render json: { errors: [ e.message ] }, status: :unprocessable_content
    end
  end
end
