class ListingsController < ApplicationController
  def index
    @filters = params.permit(:q, :facility_id, :category)
    @facilities = Facility.order(:name)
    @items = Item.search(query: @filters[:q], facility_id: @filters[:facility_id], category: @filters[:category])
  end

  def show
    @item = Item.available.includes(:facility).find(params[:id])
    @claim = Claim.new
  end
end
