require "test_helper"

class TrackTest < ActiveSupport::TestCase
  test "should create valid track" do
    track = Track.new(
      name: "Test Track",
      notes: "A test track",
      user: users(:one)
    )
    assert track.valid?
    assert track.save
  end

  test "should require name" do
    track = Track.new(
      notes: "A test track",
      user: users(:one)
    )
    assert_not track.valid?
    assert_includes track.errors[:name], "can't be blank"
  end

  test "should require user" do
    track = Track.new(
      name: "Test Track",
      notes: "A test track"
    )
    assert_not track.valid?
    assert_includes track.errors[:user], "must exist"
  end

  test "should have many resources" do
    track = tracks(:ruby_track)
    assert_respond_to track, :resources
    assert track.resources.include?(resources(:ruby_basics))
  end

  test "should have many plans" do
    track = tracks(:ruby_track)
    assert_respond_to track, :plans
    assert track.plans.include?(plans(:ruby_plan))
  end

  test "should have many progress events" do
    track = tracks(:ruby_track)
    assert_respond_to track, :progress_events
  end

  test "should destroy dependent resources when track is destroyed" do
    track = tracks(:ruby_track)
    resource_count = track.resources.count
    assert resource_count > 0
    
    assert_difference 'Resource.count', -resource_count do
      track.destroy
    end
  end

  test "should scope by user" do
    user_one_tracks = Track.where(user: users(:one))
    user_two_tracks = Track.where(user: users(:two))
    
    assert user_one_tracks.include?(tracks(:ruby_track))
    assert user_one_tracks.include?(tracks(:rails_track))
    assert_not user_one_tracks.include?(tracks(:javascript_track))
    
    assert user_two_tracks.include?(tracks(:javascript_track))
    assert_not user_two_tracks.include?(tracks(:ruby_track))
  end
end