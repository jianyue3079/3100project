module Staff
  class ItemsController < BaseController
    before_action :find_item, only: %i[show edit update]

    def index
      @items = facility_items.order(found_date: :desc, id: :desc)
    end

    def show
      @claims = @item.claims.order(created_at: :desc)
    end

    def new
      @item = facility_items.build(found_date: Date.current)
    end

    def create
      @item = facility_items.build(item_params)
      if @item.save
        redirect_to staff_item_path(@item), notice: "Item listed.", status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @item.update(item_params)
        redirect_to staff_item_path(@item), notice: "Item updated.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def find_item
      @item = facility_items.find(params[:id])
    end

    def item_params
      params.require(:item).permit(:name, :category, :found_date, :description)
    end
  end
end
