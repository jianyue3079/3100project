module Staff
  class ClaimsController < BaseController
    before_action :find_claim

    def show
    end

    def approve
      review(:approve, "Claim approved. Confirm collection when the claimant picks up the item.")
    end

    def reject
      review(:reject, "Claim rejected. The listing is available again.")
    end

    def collect
      review(:collect, "Collection confirmed.")
    end

    private

    def find_claim
      @claim = Claim.where(item_id: facility_items.select(:id)).includes(:item).find(params[:id])
    end

    def review(action, notice)
      @claim.review!(action, staff: current_user)
      redirect_to staff_claim_path(@claim), notice: notice, status: :see_other
    rescue Claim::InvalidAction => error
      flash.now[:alert] = error.message
      render :show, status: :conflict
    end
  end
end
