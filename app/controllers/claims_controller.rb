class ClaimsController < ApplicationController
  before_action :require_member

  def index
    @claims = current_user.claims.includes(item: :facility).order(created_at: :desc)
  end

  def create
    @item = Item.find(params[:listing_id])
    @claim = current_user.claims.build(params.require(:claim).permit(:evidence_description, :contact_details))
    @claim.item = @item
    @claim.submit!
    redirect_to claims_path, notice: "Claim submitted.", status: :see_other
  rescue Claim::InvalidAction => error
    render "shared/error", locals: { message: error.message }, status: :conflict
  rescue ActiveRecord::RecordInvalid
    render "listings/show", status: :unprocessable_entity
  end
end
