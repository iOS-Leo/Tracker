import Foundation

enum Constants {
    
    // MARK: - Localized Texts
    enum Text {
        
        // MARK: - Screens / Navigation Titles
        enum Titles {
            static let trackers = NSLocalizedString("title_trackers", comment: "Main screen title")
            static let category = NSLocalizedString("title_category", comment: "Category label")
            static let newCategory = NSLocalizedString("title_new_category", comment: "New category screen title")
            static let createTracker = NSLocalizedString("title_create_tracker", comment: "Create tracker screen title")
            static let newHabit = NSLocalizedString("title_new_habit", comment: "New habit screen title")
            static let editHabit = NSLocalizedString("title_edit_habit", comment: "Edit habit screen title")
            static let editEvent = NSLocalizedString("title_edit_event", comment: "Edit event screen title")
            static let newEvent = NSLocalizedString("title_new_event", comment: "New irregular event screen title")
            static let statistics = NSLocalizedString("title_statistics", comment: "Statistics screen title")
        }
        
        // MARK: - Onboarding & Empty States
        enum Onboarding {
            static let buttonTitle = NSLocalizedString("onboarding_button_title", comment: "Onboarding action button title")
            static let page1Title = NSLocalizedString("onboarding_page1_title", comment: "First onboarding page title")
            static let page2Title = NSLocalizedString("onboarding_page2_title", comment: "Second onboarding page title")
        }
        
        enum Placeholders {
            static let search = NSLocalizedString("placeholder_search", comment: "Search bar placeholder")
            static let trackerName = NSLocalizedString("placeholder_tracker_name", comment: "Tracker name placeholder")
            static let categoryName = NSLocalizedString("placeholder_category_name", comment: "Category name placeholder")
        }
        
        enum Labels {
            static let whatToTrack = NSLocalizedString("text_what_to_track", comment: "Onboarding and empty state question")
            static let habitsAndEvents = NSLocalizedString("text_habits_and_events", comment: "Subtitle about combining habits")
            static let nothingFound = NSLocalizedString("label_nothing_found", comment: "Empty search result label")
            static let noStatsData = NSLocalizedString("label_no_stats_data", comment: "Empty statistics state text")
            static let habitLimit = NSLocalizedString("warning_habit_limit", comment: "Character limit warning")
            static let everyDay = NSLocalizedString("label_every_day", comment: "Every day schedule label")
            
            // Названия секций и параметров создания трекера
            static let emoji = NSLocalizedString("label_emoji", comment: "Emoji selection label")
            static let color = NSLocalizedString("label_color", comment: "Color selection label")
            static let schedule = NSLocalizedString("label_schedule", comment: "Schedule selection label")
            static let pinned = NSLocalizedString("section_pinned", comment: "Pinned trackers section title")
        }
        
        // MARK: - Buttons & Controls
        enum Buttons {
            static let addCategory = NSLocalizedString("button_add_category", comment: "Add category button")
            static let done = NSLocalizedString("button_done", comment: "Done button")
            static let habit = NSLocalizedString("button_habit", comment: "Habit type button")
            static let irregularEvent = NSLocalizedString("button_irregular_event", comment: "Irregular event type button")
            static let create = NSLocalizedString("button_create", comment: "Create button")
            static let cancel = NSLocalizedString("button_cancel", comment: "Cancel button")
            static let delete = NSLocalizedString("button_delete", comment: "Delete button")
            static let edit = NSLocalizedString("button_edit", comment: "Edit button")
            static let filters = NSLocalizedString("button_filters", comment: "Filters button title")
        }
        
        // MARK: - Context Menu
        enum ContextMenu {
            static let pin = NSLocalizedString("action_pin", comment: "Context menu pin action")
            static let unpin = NSLocalizedString("action_unpin", comment: "Context menu unpin action")
            static let edit = NSLocalizedString("action_edit", comment: "Context menu edit action")
            static let delete = NSLocalizedString("action_delete", comment: "Context menu delete action")
        }
        
        // MARK: - Alerts & Dialogs
        enum Alerts {
            static let deleteTrackerConfirm = NSLocalizedString("alert_delete_tracker_confirm", comment: "Tracker deletion confirmation message")
            static let deleteCategoryConfirm = NSLocalizedString("alert_confirm_delete_category", comment: "Category deletion confirmation")
        }
        
        // MARK: - Filters
        enum Filters {
            static let all = NSLocalizedString("filter_all", comment: "Filter: All trackers")
            static let today = NSLocalizedString("filter_today", comment: "Filter: Trackers for today")
            static let completed = NSLocalizedString("filter_completed", comment: "Filter: Completed trackers")
            static let uncompleted = NSLocalizedString("filter_uncompleted", comment: "Filter: Uncompleted trackers")
        }
        
        // MARK: - Statistics Metric Labels
        enum Statistics {
            static let bestPeriod = NSLocalizedString("stat_best_period", comment: "Best streak label")
            static let perfectDays = NSLocalizedString("stat_perfect_days", comment: "Perfect days label")
            static let completed = NSLocalizedString("stat_completed", comment: "Total completed label")
            static let average = NSLocalizedString("stat_average", comment: "Average value label")
        }
        
        // MARK: - Days of Week
        enum Days {
            static let monday = NSLocalizedString("monday", comment: "Monday")
            static let tuesday = NSLocalizedString("tuesday", comment: "Tuesday")
            static let wednesday = NSLocalizedString("wednesday", comment: "Wednesday")
            static let thursday = NSLocalizedString("thursday", comment: "Thursday")
            static let friday = NSLocalizedString("friday", comment: "Friday")
            static let saturday = NSLocalizedString("saturday", comment: "Saturday")
            static let sunday = NSLocalizedString("sunday", comment: "Sunday")
            
            static let monShort = NSLocalizedString("day_mon_short", comment: "Mon short")
            static let tueShort = NSLocalizedString("day_tue_short", comment: "Tue short")
            static let wedShort = NSLocalizedString("day_wed_short", comment: "Wed short")
            static let thuShort = NSLocalizedString("day_thu_short", comment: "Thu short")
            static let friShort = NSLocalizedString("day_fri_short", comment: "Fri short")
            static let satShort = NSLocalizedString("day_sat_short", comment: "Sat short")
            static let sunShort = NSLocalizedString("day_sun_short", comment: "Sun short")
        }
    }
    
    // MARK: - Tab Bar Titles
    enum TabBar {
        static let trackers = NSLocalizedString("tab_trackers", comment: "Tab bar trackers tab")
        static let statistics = NSLocalizedString("tab_statistics", comment: "Tab bar statistics tab")
    }
    
    // MARK: - SFSymbol / System Assets Names
    enum Icons {
        static let checkmark = "checkmark"
        static let plus = "plus"
    }
}
