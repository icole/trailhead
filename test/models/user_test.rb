require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should create valid user" do
    user = User.new(
      email_address: "test@example.com",
      password: "password123"
    )
    assert user.valid?
    assert user.save
  end

  test "should require email address" do
    user = User.new(password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end

  test "should require unique email address" do
    existing_user = users(:one)
    user = User.new(
      email_address: existing_user.email_address,
      password: "password123"
    )
    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "should normalize email address" do
    user = User.create!(
      email_address: "  TEST@Example.COM  ",
      password: "password123"
    )
    assert_equal "test@example.com", user.email_address
  end

  test "should have many tracks" do
    user = users(:one)
    assert_respond_to user, :tracks
    assert user.tracks.include?(tracks(:ruby_track))
  end

  test "should have many sessions" do
    user = users(:one)
    assert_respond_to user, :sessions
  end

  test "should destroy dependent tracks when user is destroyed" do
    user = users(:one)
    track_count = user.tracks.count
    assert track_count > 0
    
    assert_difference 'Track.count', -track_count do
      user.destroy
    end
  end
end
