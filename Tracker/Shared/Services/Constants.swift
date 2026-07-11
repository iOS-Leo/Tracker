import UIKit

enum Constants {
    // MARK: - UI Texts
    enum UI {
        enum Titles {
            static let trackers = "Трекеры"
            static let category = "Категория"
            static let newCategory = "Новая категория"
            static let createTracker = "Создание трекера"
            static let newHabit = "Новая привычка"
            static let editHabit = "Редактирование привычки"
            static let editEvent = "Редактирование события"
            static let newEvent = "Новое нерегулярное событие"
            static let habitsAndEvents = "Привычки и события можно\nобъединить по смыслу"
            static let whatToTrack = "Что будем отслеживать?"
            static let emoji = "Emoji"
            static let color = "Цвет"
            static let schedule = "Расписание"
        }
        
        enum ContextMenu {
            static let pin = "Закрепить"
            static let unpin = "Открепить"
            static let edit = "Редактировать"
            static let delete = "Удалить"
        }
        
        enum Buttons {
            static let addCategory = "Добавить категорию"
            static let done = "Готово"
            static let habit = "Привычка"
            static let irregularEvent = "Нерегулярное событие"
            static let create = "Создать"
            static let cancel = "Отменить"
            static let delete = "Удалить"
            static let edit = "Редактировать"
        }
        
        enum Placeholders {
            static let categoryName = "Введите название категории"
            static let trackerName = "Введите название трекера"
            static let search = "Поиск"
            static let habitLimit = "Ограничение 38 символов"
            static let confirmDelete = "Эта категория точно не нужна?"
        }

        enum Labels {
            static let nothingFound = "Ничего не найдено"
            static let whatToTrack = "Что будем отслеживать?"
            static let everyDay = "Каждый день"
        }
        
        enum Alerts {
            static let deleteConfirm = "Уверены, что хотите удалить трекер?"
        }
    }
    
    enum Icons {
        static let checkmark = "checkmark"
        static let plus = "plus"
    }
    
    enum TabBar {
        static let trackers = "Трекеры"
        static let statistics = "Статистика"
    }
}
