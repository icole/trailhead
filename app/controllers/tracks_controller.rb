class TracksController < ApplicationController
  before_action :set_track, only: [ :show, :edit, :update, :destroy ]

  def index
    @tracks = Current.user.tracks.order(:name)
    @active_tracks = @tracks.active
    @paused_tracks = @tracks.paused
    @archived_tracks = @tracks.archived
  end

  def show
    @resources = @track.resources.includes(:resource_units).order(:title)
  end

  def new
    @track = Current.user.tracks.build
  end

  def create
    @track = Current.user.tracks.build(track_params)

    if @track.save
      redirect_to @track, notice: "Track created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @track.update(track_params)
      redirect_to @track, notice: "Track updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @track.destroy
    redirect_to tracks_path, notice: "Track deleted successfully."
  end

  private

  def set_track
    @track = Current.user.tracks.find(params[:id])
  end

  def track_params
    params.require(:track).permit(:name, :status, :notes)
  end
end
