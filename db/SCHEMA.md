# Course Tracker Database Schema

## Overview
Simple database structure for tracking progress through hobby courses.

## Tables

### `users`
- `id` - Primary key
- `email_address` - Unique email for login
- `password_digest` - Encrypted password
- `created_at`, `updated_at` - Timestamps

### `tracks`
- `id` - Primary key
- `name` - Track name (e.g., "Photography Basics")
- `status` - active/paused/archived
- `notes` - Optional description
- `user_id` - Foreign key to users
- `created_at`, `updated_at` - Timestamps

### `resources`
- `id` - Primary key
- `title` - Course title
- `provider` - Optional course provider
- `external_url` - Optional link to course
- `notes` - Optional notes
- `track_id` - Foreign key to tracks
- `created_at`, `updated_at` - Timestamps

### `resource_units`
- `id` - Primary key
- `title` - Task/lesson title
- `position` - Order within course
- `duration_minutes` - Optional estimated time
- `required` - Boolean (true/false)
- `completed` - Boolean completion status
- `completed_at` - Timestamp when completed
- `resource_id` - Foreign key to resources
- `created_at`, `updated_at` - Timestamps

## Relationships

```
User
├── has_many :tracks
    └── has_many :resources
        └── has_many :resource_units
```

## Indexes
- `users.email_address` - Unique index for login
- `tracks.status` - For filtering by status
- `resource_units.[resource_id, position]` - Unique index for ordering
- `resource_units.completed` - For progress queries

## Key Features
- **Simple Structure**: Only 4 tables needed
- **Progress Tracking**: Boolean completion with timestamps
- **Flexible Organization**: Tracks → Courses → Tasks
- **Performance**: Proper indexes for common queries