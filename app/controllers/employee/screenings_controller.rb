require "set"

class Employee::ScreeningsController < ApplicationController
  # GET /employee/screenings
  def index
    screenings = Screening.all
    @employee_screenings = screenings.includes(:movie, :room)
  end

  def new
    @screening = Screening.new

    @movies = load_movies
    @rooms = Room.all
  end

  def create
    @screening = Screening.new(employee_screening_params)
    set_ends_at(@screening)

    if @screening.save
      redirect_to employee_screenings_path, notice: "Screening created successfully"
    else
      @movies = load_movies
      @rooms = Room.all
      flash.now[:alert] = @screening.errors.full_messages.first
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @screening = Screening.find(params[:id])
    @movies = load_movies
    @rooms = Room.all
  end

  def update
    @screening = Screening.find(params[:id])
    @screening.assign_attributes(employee_screening_params)
    set_ends_at(@screening)

    if @screening.save
      redirect_to employee_screenings_path, notice: "Screening updated successfully"
    else
      @movies = load_movies
      @rooms = Room.all
      flash.now[:alert] = @screening.errors.full_messages.first
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    screening = Screening.find(params[:id])
    if screening.destroy
      redirect_to employee_screenings_path, notice: "Screening deleted successfully"
    else
      redirect_to employee_screenings_path, alert: screening.errors.full_messages.first
    end
  end

  private

  def employee_screening_params
    params.require(:screening).permit(:movie_id, :room_id, :starts_at, :price)
  end

  def load_movies
    @movies = Movie.all
  end

  def set_ends_at(screening)
    return if screening.movie.blank? || screening.starts_at.blank?

    screening.ends_at = screening.starts_at + screening.movie.duration_minutes.minutes
  end
end
