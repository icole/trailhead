require "test_helper"

class UserWorkflowTest < ActionDispatch::IntegrationTest
  test "complete user journey from signup to task completion" do
    # 1. User signs up
    get new_registration_url
    assert_response :success
    
    assert_difference('User.count') do
      post registration_url, params: {
        user: {
          email_address: "newuser@example.com",
          password: "password123"
        }
      }
    end
    assert_redirected_to root_url
    follow_redirect!
    
    user = User.find_by(email_address: "newuser@example.com")
    assert user.present?
    
    # 2. User creates a track
    get new_track_url
    assert_response :success
    
    assert_difference('Track.count') do
      post tracks_url, params: {
        track: {
          title: "My Learning Journey",
          description: "Learning programming"
        }
      }
    end
    track = Track.last
    assert_redirected_to track_url(track)
    follow_redirect!
    
    # 3. User adds a resource
    get new_track_resource_url(track)
    assert_response :success
    
    assert_difference('Resource.count') do
      assert_difference('ResourceUnit.count', 3) do
        post track_resources_url(track), params: {
          resource: {
            title: "Programming Course",
            description: "Learn to code",
            course_outline: "1. Basics (30 min)\n2. Intermediate (45 min)\n3. Advanced (60 min)",
            default_duration: 30
          }
        }
      end
    end
    resource = Resource.last
    assert_redirected_to track_resource_url(track, resource)
    follow_redirect!
    
    # 4. User creates a study plan
    get new_track_resource_plan_url(track, resource)
    assert_response :success
    
    assert_difference('Plan.count') do
      assert_difference('Task.count', 3) do # 3 units should create 3 tasks
        post track_resource_plans_url(track, resource), params: {
          plan: {
            target_date: 2.weeks.from_now.to_date,
            start_on: Date.current,
            session_minutes: 30,
            units_per_session: 1,
            weekdays: [1, 2, 3, 4, 5]
          }
        }
      end
    end
    plan = Plan.last
    assert_redirected_to track_resource_plan_url(track, resource, plan)
    
    # 5. User views today page
    get today_url
    assert_response :success
    
    # 6. User completes a task
    task = plan.tasks.first
    task.update!(scheduled_for: Date.current) # Ensure task is for today
    
    assert_difference('ProgressEvent.count') do
      patch complete_task_url(task), headers: { 'Content-Type': 'application/json' }
      assert_response :success
    end
    
    task.reload
    assert_equal 'done', task.state
    
    # 7. Verify progress is tracked
    progress_event = ProgressEvent.last
    assert_equal track, progress_event.track
    assert_equal 'completed_task', progress_event.event_type
    assert_equal task.duration_minutes, progress_event.minutes
  end

  test "user can complete future tasks ahead of schedule" do
    user = users(:one)
    sign_in(user)
    
    # Get the today page
    get today_url
    assert_response :success
    
    # Should see upcoming tasks section
    assert_select "h2", text: /Upcoming/
    
    # Complete a future task
    future_task = tasks(:future_task)
    assert future_task.scheduled_for > Date.current
    
    patch complete_task_url(future_task), headers: { 'Content-Type': 'application/json' }
    assert_response :success
    
    response_data = JSON.parse(@response.body)
    assert response_data['success']
    assert_match /ahead of schedule/, response_data['message']
    
    future_task.reload
    assert_equal 'done', future_task.state
  end

  test "user can navigate through upcoming tasks page" do
    user = users(:one)
    sign_in(user)
    
    # Navigate to upcoming page
    get upcoming_url
    assert_response :success
    assert_select "h1", "Upcoming Lessons"
    
    # Should group tasks by date
    assert_select "h2", minimum: 1 # At least one date group
    
    # Should show task cards with action buttons
    future_task = tasks(:future_task)
    assert_select "[data-task-id='#{future_task.id}']"
    
    # Complete button should say "Complete Now" for future tasks
    assert_select "button", text: /Complete Now/
  end

  test "user can skip and nudge tasks" do
    user = users(:one)
    sign_in(user)
    
    task = tasks(:today_task)
    original_date = task.scheduled_for
    
    # Skip task
    patch skip_task_url(task), headers: { 'Content-Type': 'application/json' }
    assert_response :success
    
    task.reload
    assert task.scheduled_for > original_date
    
    # Create another task for nudging
    another_task = Task.create!(
      plan: plans(:ruby_plan),
      resource_unit: resource_units(:ruby_methods),
      scheduled_for: Date.current,
      duration_minutes: 30,
      state: 'pending'
    )
    
    # Nudge task
    patch nudge_task_url(another_task), headers: { 'Content-Type': 'application/json' }
    assert_response :success
    
    another_task.reload
    assert another_task.scheduled_for >= Date.current + 1.day
  end

  test "user can manage multiple tracks and resources" do
    user = users(:one)
    sign_in(user)
    
    # View all tracks
    get tracks_url
    assert_response :success
    
    # User should see their tracks
    user.tracks.each do |track|
      assert_select "h3", track.title
    end
    
    # Navigate to a specific track
    track = tracks(:ruby_track)
    get track_url(track)
    assert_response :success
    
    # Should see track's resources
    track.resources.each do |resource|
      assert_select "text()", /#{resource.title}/
    end
    
    # Can edit track
    get edit_track_url(track)
    assert_response :success
    
    patch track_url(track), params: {
      track: { title: "Updated Track Title" }
    }
    assert_redirected_to track_url(track)
    
    track.reload
    assert_equal "Updated Track Title", track.name
  end

end