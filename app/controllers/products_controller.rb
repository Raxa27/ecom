class ProductsController < ApplicationController
  
  def index
    @products = Product.includes(:category).all
    
    # Category filter
    if params[:category_id].present?
      @products = @products.where(category_id: params[:category_id])
    end
    
    @categories = Category.all
  end

  def show
    @product = Product.find(params[:id])
  end

end