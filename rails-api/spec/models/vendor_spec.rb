require_relative '../rails_helper'

RSpec.describe Vendor, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  password = Faker::Internet.password(min_length: 8)
  let(:test_vendor) { create(:vendor) }
  let(:valid_attributes) do
    {
      first_name: Faker::Name.first_name,
      last_name: Faker::Name.last_name,
      email: Faker::Internet.email,
      password: password
    }
  end

  def build_vendor(overrides = {})
    build(:vendor, valid_attributes.merge(overrides))
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build_vendor).to be_valid
    end

    it 'is invalid without a first_name' do
      vendor = build_vendor(first_name: nil)
      expect(vendor).not_to be_valid
      expect(vendor.errors.details[:first_name]).to include(error: :blank)
    end
    it 'is invalid without a last_name' do
      vendor = build_vendor(last_name: nil)
      expect(vendor).not_to be_valid
      expect(vendor.errors.details[:last_name]).to include(error: :blank)
    end

    describe 'email' do
      it 'is invalid without an email' do
        vendor = build_vendor(email: nil)
        expect(vendor).not_to be_valid
        expect(vendor.errors.details[:email]).to include(error: :blank)
      end

      it 'is invalid with a malformed email' do
        [ 'sam@', 'no-at-sign', 'with space@mail.com' ].each do |email|
          vendor = build_vendor(email: email)
          expect(vendor).not_to be_valid, "expected #{email.inspect} to be invalid"
          expect(vendor.errors.details[:email]).to include(a_hash_including(error: :invalid))
        end
      end

      it 'is invalid when email is already taken' do
        vendor = build_vendor(email: test_vendor.email)
        expect(vendor).not_to be_valid
        expect(vendor.errors.details[:email]).to include(a_hash_including(error: :taken))
      end

      it 'treats email uniqueness case-insensitively' do
        vendor = build_vendor(email: test_vendor.email.upcase)
        expect(vendor).not_to be_valid
        expect(vendor.errors.details[:email]).to include(a_hash_including(error: :taken))
      end

      it 'adds the "taken" error only once' do
        vendor = build_vendor(email: test_vendor.email)
        vendor.valid?
        expect(vendor.errors.details[:email].count { |e| e[:error] == :taken }).to eq(1)
      end
    end
  end

  describe 'email normalization' do
    it 'downcases email before saving' do
      vendor = build_vendor(email: 'John.Doe@Example.COM')
      vendor.save!
      expect(vendor.reload.email).to eq('john.doe@example.com')
    end

    it 'strips whitespace from email' do
      vendor = build_vendor(email: '  john.doe@example.com ')
      vendor.save!
      expect(vendor.reload.email).to eq('john.doe@example.com')
    end
  end

  describe 'database_authenticatable' do
    it 'stores an encrypted password, not the plain text' do
      vendor = build_vendor
      vendor.save!
      expect(vendor.encrypted_password).to be_present
      expect(vendor.encrypted_password).not_to eq(password)
    end

    it 'authenticates with the correct password' do
      vendor = build_vendor
      vendor.save!
      expect(vendor.valid_password?(password)).to be true
    end

    it 'rejects an incorrect password' do
      expect(test_vendor.valid_password?('wrong-password')).to be false
    end
  end

  describe 'associations' do
    it 'can have many shops' do
      shop1 = test_vendor.shops.create!(name: 'Shop One')
      shop2 = test_vendor.shops.create!(name: 'Shop Two')
      expect(test_vendor.shops).to include(shop1)
      expect(test_vendor.shops).to include(shop2)
    end

    it 'destroys owned shops when the vendor is destroyed' do
      test_vendor.shops.create!(name: 'Shop One')
      test_vendor.shops.create!(name: 'Shop Two')
      expect { test_vendor.destroy }.to change { Shop.where(vendor_id: test_vendor.id).count }.to(0)
    end

    it { is_expected.to have_many(:shops).dependent(:destroy) }
  end

  describe 'recoverable' do
    it 'generates a reset password token when sending reset instructions' do
      expect { test_vendor.send_reset_password_instructions }
        .to change { test_vendor.reload.reset_password_token }.from(nil)
    end

    it 'expires the reset password period after 6 hours' do
      test_vendor.send_reset_password_instructions
      expect(test_vendor.reset_password_period_valid?).to be true

      travel 7.hours do
        expect(test_vendor.reset_password_period_valid?).to be false
      end
    end
  end

  describe 'rememberable' do
    it 'sets remember_created_at on remember_me!' do
      test_vendor.remember_me!
      expect(test_vendor.reload.remember_created_at).to be_present
    end

    it 'clears remember_created_at on forget_me!' do
      test_vendor.remember_me!
      test_vendor.forget_me!
      expect(test_vendor.reload.remember_created_at).to be_nil
    end
  end
end
