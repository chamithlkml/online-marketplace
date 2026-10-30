module RequestMacros
  def login_vendor
    before(:each) do
      sign_in FactoryBot.create(:vendor) # Using factory bot as an example
    end
  end
end
