# Course Progress Tracker

A simple Rails app to track your progress through hobby courses. Click on course tasks to mark them as complete using Hotwire for seamless updates.

## Features

- **Track Multiple Hobbies**: Organize courses into different tracks (e.g., Photography, Cooking, Music)
- **Course Management**: Add courses with multiple tasks/lessons
- **Progress Tracking**: Click to mark tasks complete with instant visual feedback
- **Progress Overview**: See completion percentages for tracks and individual courses
- **Simple Interface**: Clean, focused UI without complex scheduling

## Getting Started

1. **Setup**
   ```bash
   bundle install
   bin/setup_fresh_db
   ```

2. **Run the app**
   ```bash
   rails server
   ```

3. **Login**
   - Email: `test@example.com`
   - Password: `password123`

### Alternative Setup
If you prefer manual setup:
```bash
bundle install
rails db:create db:migrate db:seed
```

## Usage

1. **Create a Track**: Start by creating a track for your hobby (e.g., "Photography Basics")
2. **Add Courses**: Add courses/resources to your track
3. **Add Tasks**: Each course can have multiple tasks or lessons
4. **Track Progress**: Click the circle next to any task to mark it complete
5. **Monitor Progress**: See your overall progress on the track overview

## Technology

- **Rails 8.0** with Hotwire (Turbo + Stimulus)
- **PostgreSQL** database
- **Tailwind CSS** for styling
- **Turbo Streams** for real-time task completion updates

## Simplified Architecture

This app focuses on the essentials:
- **Users** can have multiple **Tracks** (hobby areas)
- **Tracks** contain **Resources** (courses)
- **Resources** have **ResourceUnits** (tasks/lessons)
- Tasks can be marked complete with a simple click

No complex scheduling, sessions, or progress events - just simple course progress tracking!
