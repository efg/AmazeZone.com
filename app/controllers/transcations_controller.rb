class TranscationsController < ApplicationController
  before_action :set_transcation, only: %i[ show edit update destroy ]

  # GET /transcations or /transcations.json
  def index
    @transcations = Transcation.all
  end

  # GET /transcations/1 or /transcations/1.json
  def show
  end

  # GET /transcations/new
  def new
    @transcation = Transcation.new

    # We add these lines so that the selected product’s data fields and user’s credit cards are available to the views at the front end
    if @product.nil?
      @product = Product.find(params[:product_id])
    end
    @credit_cards = current_user.credit_cards

  end

  # GET /transcations/1/edit
  def edit
  end

  # POST /transcations or /transcations.json
  def create
    @transcation = Transcation.new(transcation_params)

    # We create the transaction number using a random string of length 10
    @transaction.transaction_number = Array.new(10){[*"A".."Z", *"0".."9"].sample}.join
    @product = Product.find(params[:transaction][:product_id])
    # We link the transaction to the current user and their credit card
    @transaction.user = Array.new(10){[*"A".."Z", *"0".."9"].sample}.join # insert the correct call to an appropriate function here
    # We update the original product quantity
    @product.quantity = @product.quantity - @transaction.quantity
    @product.save

    respond_to do |format|
      if @transcation.save
        format.html { redirect_to @transcation, notice: "Transcation was successfully created." }
        format.json { render :show, status: :created, location: @transcation }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @transcation.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /transcations/1 or /transcations/1.json
  def update
    respond_to do |format|
      if @transcation.update(transcation_params)
        format.html { redirect_to @transcation, notice: "Transcation was successfully updated." }
        format.json { render :show, status: :ok, location: @transcation }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @transcation.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /transcations/1 or /transcations/1.json
  def destroy
    @transcation.destroy!

    respond_to do |format|
      format.html { redirect_to transcations_path, status: :see_other, notice: "Transcation was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  # GET /transactions or /transactions.json
  def index
    if current_user.id != nil
      @transactions = Transaction.where(user_id: current_user.id)
    else
      # if current user is not null, assign all transactions
      @transactions = Transaction.all
    end
  end


  private
    # Use callbacks to share common setup or constraints between actions.
    def set_transcation
      @transcation = Transcation.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def transcation_params
      params.fetch(:transcation, {})
      params.require(:transaction).permit(:quantity, :total_cost, :product_id, :credit_card_id)
    end
end
