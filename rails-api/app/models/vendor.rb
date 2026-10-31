class Vendor < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: self
  validates :first_name, :last_name, presence: true
  has_many :shops, dependent: :destroy

  def self.ransackable_attributes(auth_object = nil)
    %w[id email first_name last_name] + _ransackers.keys
  end

  def self.ransackable_associations(auth_object = nil)
    %w[shops]
  end

  def self.ransortable_attributes(auth_object = nil)
    ransackable_attributes(auth_object)
  end
end
