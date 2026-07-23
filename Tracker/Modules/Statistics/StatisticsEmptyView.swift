import UIKit

final class StatisticsEmptyView: UIView {
    
    private let emojiImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .statStub)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.Text.Labels.noStatsData
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .secondaryLabel 
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    private func setupUI() {
        self.backgroundColor = AppColors.primaryBackground
        
        addSubview(emojiImageView)
        addSubview(messageLabel)
        
        NSLayoutConstraint.activate([
            emojiImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            emojiImageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -40),
            emojiImageView.widthAnchor.constraint(equalToConstant: 80),
            emojiImageView.heightAnchor.constraint(equalToConstant: 80),
            
            messageLabel.topAnchor.constraint(equalTo: emojiImageView.bottomAnchor, constant: 20),
            messageLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
            messageLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40)
        ])
    }
}
