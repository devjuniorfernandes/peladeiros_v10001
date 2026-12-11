<?php

use Illuminate\Support\Facades\Schedule;

Schedule::command('peladeiros:send-match-reminders')->hourly();
