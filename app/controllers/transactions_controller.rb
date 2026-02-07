class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[ show edit update destroy ]

  # GET /transactions or /transactions.json
  def index
    @transactions = Transaction.all
  end

  # GET /transactions/1 or /transactions/1.json
  def show
  end

  # GET /transactions/new
  def new
    @transaction = Transaction.new

    # 1. Find the product safely
    # logic: If the ID is valid, we get the product.
    @product = Product.find(params[:product_id])

    # 2. Load the user's credit cards for the dropdown
    @credit_cards = current_user.credit_cards

  rescue ActiveRecord::RecordNotFound
    # 3. Handle the error if the ID is bad or missing
    redirect_to products_path, alert: "Product not found!"
  end

  # GET /transactions/1/edit
  def edit
  end

  # POST /transactions or /transactions.json
  def create
    @transaction = Transaction.new(transaction_params)

    # 1. Manually assign the logged-in user
    @transaction.user = current_user

    # 2. Re-fetch product to calculate cost (prevents price tampering in the browser)
    @product = Product.find(@transaction.product_id)
    @transaction.total_cost = @transaction.quantity * @product.price

    respond_to do |format|
      # Wrap in a transaction so if stock update fails, the purchase doesn't save
      ActiveRecord::Base.transaction do
        if @transaction.save
          # 3. Reduce the inventory count
          new_quantity = @product.quantity - @transaction.quantity
          @product.update!(quantity: new_quantity)

          format.html { redirect_to @transaction, notice: "Transaction was successfully created." }
          format.json { render :show, status: :created, location: @transaction }
        else
          format.html { render :new, status: :unprocessable_entity }
          format.json { render json: @transaction.errors, status: :unprocessable_entity }
        end
      end
    rescue ActiveRecord::RecordInvalid => e
      format.html { render :new, status: :unprocessable_entity, alert: "Transaction failed." }
    end
  end

  # PATCH/PUT /transactions/1 or /transactions/1.json
  def update
    respond_to do |format|
      if @transaction.update(transaction_params)
        format.html { redirect_to @transaction, notice: "Transaction was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @transaction }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @transaction.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /transactions/1 or /transactions/1.json
  def destroy
    @transaction.destroy!

    respond_to do |format|
      format.html { redirect_to transactions_path, notice: "Transaction was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
  # Use callbacks to share common setup or constraints between actions.
  def set_transaction
    @transaction = Transaction.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def transaction_params
    # We permit quantity, product_id, and credit_card_id from the form.
    # Note: total_cost is usually calculated in the controller for security.
    params.require(:transaction).permit(:quantity, :product_id, :credit_card_id, :total_cost)
  end
end
