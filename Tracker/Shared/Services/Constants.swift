//import UIKit
//
//enum Constants {
//    // MARK: - UI Texts
//    enum UI {
//        enum Titles {
//            static let trackers = "Трекеры"
//            static let category = "Категория"
//            static let newCategory = "Новая категория"
//            static let createTracker = "Создание трекера"
//            static let newHabit = "Новая привычка"
//            static let editHabit = "Редактирование привычки"
//            static let editEvent = "Редактирование события"
//            static let newEvent = "Новое нерегулярное событие"
//            static let habitsAndEvents = "Привычки и события можно\nобъединить по смыслу"
//            static let whatToTrack = "Что будем отслеживать?"
//            static let emoji = "Emoji"
//            static let color = "Цвет"
//            static let schedule = "Расписание"
//        }
//
//        enum ContextMenu {
//            static let pin = "Закрепить"
//            static let unpin = "Открепить"
//            static let edit = "Редактировать"
//            static let delete = "Удалить"
//        }
//
//        enum Buttons {
//            static let addCategory = "Добавить категорию"
//            static let done = "Готово"
//            static let habit = "Привычка"
//            static let irregularEvent = "Нерегулярное событие"
//            static let create = "Создать"
//            static let cancel = "Отменить"
//            static let delete = "Удалить"
//            static let edit = "Редактировать"
//        }
//
//        enum Placeholders {
//            static let categoryName = "Введите название категории"
//            static let trackerName = "Введите название трекера"
//            static let search = "Поиск"
//            static let habitLimit = "Ограничение 38 символов"
//            static let confirmDelete = "Эта категория точно не нужна?"
//        }
//
//        enum Labels {
//            static let nothingFound = "Ничего не найдено"
//            static let whatToTrack = "Что будем отслеживать?"
//            static let everyDay = "Каждый день"
//        }
//
//        enum Alerts {
//            static let deleteConfirm = "Уверены, что хотите удалить трекер?"
//        }
//    }
//
//    enum Icons {
//        static let checkmark = "checkmark"
//        static let plus = "plus"
//    }
//
//    enum TabBar {
//        static let trackers = "Трекеры"
//        static let statistics = "Статистика"
//    }
//}

import UIKit

enum Constants {
    // MARK: - UI Texts
    enum UI {
        enum Titles {
            static let trackers = NSLocalizedString("title_trackers", comment: "Main screen title")
            static let category = NSLocalizedString("title_category", comment: "Category label")
            static let newCategory = NSLocalizedString("title_new_category", comment: "New category screen title")
            static let createTracker = NSLocalizedString("title_create_tracker", comment: "Create tracker screen title")
            static let newHabit = NSLocalizedString("title_new_habit", comment: "New habit screen title")
            static let editHabit = NSLocalizedString("title_edit_habit", comment: "Edit habit screen title")
            static let editEvent = NSLocalizedString("title_edit_event", comment: "Edit event screen title")
            static let newEvent = NSLocalizedString("title_new_event", comment: "New irregular event screen title")
            static let habitsAndEvents = NSLocalizedString("text_habits_and_events", comment: "Subtitle about combining habits")
            static let whatToTrack = NSLocalizedString("text_what_to_track", comment: "Onboarding question")
            static let emoji = NSLocalizedString("label_emoji", comment: "Emoji selection label")
            static let color = NSLocalizedString("label_color", comment: "Color selection label")
            static let schedule = NSLocalizedString("label_schedule", comment: "Schedule selection label")
        }
        
        enum ContextMenu {
            static let pin = NSLocalizedString("action_pin", comment: "Context menu pin action")
            static let unpin = NSLocalizedString("action_unpin", comment: "Context menu unpin action")
            static let edit = NSLocalizedString("action_edit", comment: "Context menu edit action")
            static let delete = NSLocalizedString("action_delete", comment: "Context menu delete action")
        }
        
        enum Buttons {
            static let addCategory = NSLocalizedString("button_add_category", comment: "Add category button")
            static let done = NSLocalizedString("button_done", comment: "Done button")
            static let habit = NSLocalizedString("button_habit", comment: "Habit type button")
            static let irregularEvent = NSLocalizedString("button_irregular_event", comment: "Irregular event type button")
            static let create = NSLocalizedString("button_create", comment: "Create button")
            static let cancel = NSLocalizedString("button_cancel", comment: "Cancel button")
            static let delete = NSLocalizedString("button_delete", comment: "Delete button")
            static let edit = NSLocalizedString("button_edit", comment: "Edit button")
        }
        
        enum Onboarding {
            static let buttonTitle = NSLocalizedString("onboarding_button_title", comment: "Onboarding action button title")
            static let page1Title = NSLocalizedString("onboarding_page1_title", comment: "First onboarding page title")
            static let page2Title = NSLocalizedString("onboarding_page2_title", comment: "Second onboarding page title")
        }
        
        enum Placeholders {
            static let categoryName = NSLocalizedString("placeholder_category_name", comment: "Category name placeholder")
            static let trackerName = NSLocalizedString("placeholder_tracker_name", comment: "Tracker name placeholder")
            static let search = NSLocalizedString("placeholder_search", comment: "Search bar placeholder")
            static let habitLimit = NSLocalizedString("warning_habit_limit", comment: "Character limit warning")
            static let confirmDelete = NSLocalizedString("alert_confirm_delete_category", comment: "Category deletion confirmation")
        }
        
        enum Labels {
            static let nothingFound = NSLocalizedString("label_nothing_found", comment: "Empty search result label")
            static let whatToTrack = NSLocalizedString("text_what_to_track", comment: "Duplicate of Titles.whatToTrack, consider removing one")
            static let everyDay = NSLocalizedString("label_every_day", comment: "Every day schedule label")
        }
        
        enum Alerts {
            static let deleteConfirm = NSLocalizedString("alert_delete_tracker_confirm", comment: "Tracker deletion confirmation message")
        }
    }
    
    enum Icons {
        static let checkmark = "checkmark"
        static let plus = "plus"
    }
    
    enum TabBar {
        static let trackers = NSLocalizedString("tab_trackers", comment: "Tab bar trackers tab")
        static let statistics = NSLocalizedString("tab_statistics", comment: "Tab bar statistics tab")
    }
}
