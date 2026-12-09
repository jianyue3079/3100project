module Staff
  class BaseController < ApplicationController
    before_action :require_staff

    private

    def require_staff
      require_role(:staff?)
    end

    def facility_items
      current_user.facility.items
    end
  end
end
