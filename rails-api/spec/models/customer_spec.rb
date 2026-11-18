require_relative '../rails_helper'

RSpec.describe Customer, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  password = Faker::Internet.password(min_length: 8)
  let(:test_customer) { create(:customer) }
  let(:valid_attributes) do
    {
      first_name: Faker::Name.first_name,
      last_name: Faker::Name.last_name,
      email: Faker::Internet.email,
      password: password
    }
  end

  def build_customer(overrides = {})
    build(:customer, valid_attributes.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_customer).to be_valid
    end

    it 'is invalid without a first_name' do
      customer = build_customer(first_name: nil)
      expect(customer).not_to be_valid
      expect(customer.errors.details[:first_name]).to include(error: :blank)
    end
    it 'is invalid without a last_name' do
      customer = build_customer(last_name: nil)
      expect(customer).not_to be_valid
      expect(customer.errors.details[:last_name]).to include(error: :blank)
    end

    describe 'email' do
      it 'is invalid without an email' do
        customer = build_customer(email: nil)
        expect(customer).not_to be_valid
        expect(customer.errors.details[:email]).to include(error: :blank)
      end

      it 'is invalid with a malformed email' do
        [ 'sam@', 'no-at-sign', 'with space@mail.com' ].each do |email|
          customer = build_customer(email: email)
          expect(customer).not_to be_valid, "expected #{email.inspect} to be invalid"
          expect(customer.errors.details[:email]).to include(a_hash_including(error: :invalid))
        end
      end

      it 'is invalid when email is already taken' do
        customer = build_customer(email: test_customer.email)
        expect(customer).not_to be_valid
        expect(customer.errors.details[:email]).to include(a_hash_including(error: :taken))
      end

      it 'treats email uniqueness case-insensitively' do
        customer = build_customer(email: test_customer.email.upcase)
        expect(customer).not_to be_valid
        expect(customer.errors.details[:email]).to include(a_hash_including(error: :taken))
      end

      it 'adds the "taken" error only once' do
        customer = build_customer(email: test_customer.email)
        customer.valid?
        expect(customer.errors.details[:email].count { |e| e[:error] == :taken }).to eq(1)
      end
    end
  end

  describe 'email normalization' do
    it 'downcases email before saving' do
      customer = build_customer(email: 'John.Doe@Example.COM')
      customer.save!
      expect(customer.reload.email).to eq('john.doe@example.com')
    end

    it 'strips whitespace from email' do
      customer = build_customer(email: '  john.doe@example.com ')
      customer.save!
      expect(customer.reload.email).to eq('john.doe@example.com')
    end
  end

  describe 'database_authenticatable' do
    it 'stores an encrypted password, not the plain text' do
      customer = build_customer
      customer.save!
      expect(customer.encrypted_password).to be_present
      expect(customer.encrypted_password).not_to eq(password)
    end

    it 'authenticates with the correct password' do
      customer = build_customer
      customer.save!
      expect(customer.valid_password?(password)).to be true
    end

    it 'rejects an incorrect password' do
      expect(test_customer.valid_password?('wrong-password')).to be false
    end
  end

  describe 'recoverable' do
    it 'generates a reset password token when sending reset instructions' do
      expect { test_customer.send_reset_password_instructions }
        .to change { test_customer.reload.reset_password_token }.from(nil)
    end

    it 'expires the reset password period after 6 hours' do
      test_customer.send_reset_password_instructions
      expect(test_customer.reset_password_period_valid?).to be true

      travel 7.hours do
        expect(test_customer.reset_password_period_valid?).to be false
      end
    end
  end

  describe 'rememberable' do
    it 'sets remember_created_at on remember_me!' do
      test_customer.remember_me!
      expect(test_customer.reload.remember_created_at).to be_present
    end

    it 'clears remember_created_at on forget_me!' do
      test_customer.remember_me!
      test_customer.forget_me!
      expect(test_customer.reload.remember_created_at).to be_nil
    end
  end
end
