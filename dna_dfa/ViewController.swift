//
//  ViewController.swift
//  dna_dfa
//
//  Created by cihangirincaz on 5.01.2026.
//

import UIKit

class ViewController: UIViewController {
    
    // MARK: - UI Elements
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "🧬 DNA Analiz Masası"
        l.font = .boldSystemFont(ofSize: 22)
        l.textAlignment = .center
        return l
    }()
    
    private let dnaTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "DNA Dizisi (ACGT)"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .allCharacters
        return tf
    }()
    
    private let motifTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Hastalık Motifi"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .allCharacters
        return tf
    }()
    
    private let startButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("▶ Analizi Başlat", for: .normal)
        b.titleLabel?.font = .boldSystemFont(ofSize: 16)
        b.backgroundColor = .systemGreen
        b.tintColor = .white
        b.layer.cornerRadius = 8
        return b
    }()
    
    private let logTextView: UITextView = {
        let tv = UITextView()
        tv.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        tv.isEditable = false
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.layer.cornerRadius = 6
        return tv
    }()
    
    private let resultLabel: UILabel = {
        let l = UILabel()
        l.font = .boldSystemFont(ofSize: 18)
        l.textAlignment = .center
        return l
    }()
    
    private let alphabet: Set<Character> = ["A","C","G","T"]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        layout()
        startButton.addTarget(self, action: #selector(analyze), for: .touchUpInside)
    }
    
    // MARK: - Layout
    
    private func layout() {
        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            dnaTextField,
            motifTextField,
            startButton,
            logTextView,
            resultLabel
        ])
        
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            logTextView.heightAnchor.constraint(equalToConstant: 220)
        ])
    }
    
    // MARK: - DFA LOGIC (Python'daki sonraki_durum birebir)
    
    private func nextState(pattern: String, current: Int, char: Character) -> Int {
        let prefix = String(pattern.prefix(current)) + String(char)
        
        for i in stride(from: prefix.count, through: 1, by: -1) {
            if i <= pattern.count &&
                prefix.hasSuffix(pattern.prefix(i)) {
                return i
            }
        }
        return 0
    }
    
    // MARK: - Analyze
    
    @objc private func analyze() {
        guard
            let dna = dnaTextField.text?.uppercased(), !dna.isEmpty,
            let motif = motifTextField.text?.uppercased(), !motif.isEmpty
        else {
            showAlert("Eksik Veri", "DNA ve motif girilmelidir.")
            return
        }
        
        logTextView.text = ""
        resultLabel.text = ""
        
        var current = 0
        let finalState = motif.count
        
        for ch in dna {
            guard alphabet.contains(ch) else {
                showAlert("Hatalı Girdi", "Sadece A, C, G, T kullanılabilir.")
                return
            }
            
            let previous = current
            current = nextState(pattern: motif, current: current, char: ch)
            
            if current > previous {
                appendLog("✅ İlerleme: '\(ch)'  q\(previous) → q\(current)")
            } else if current < previous {
                appendLog("❌ Geri Dönüş: '\(ch)'  q\(previous) → q\(current)")
            } else {
                appendLog("⏳ Sabit: '\(ch)'  (Loop)")
            }
            
            if current == finalState {
                break
            }
        }
        
        if current == finalState {
            resultLabel.text = "SONUÇ: \(motif) POZİTİF (HASTA)"
            resultLabel.textColor = .systemRed
        } else {
            resultLabel.text = "SONUÇ: \(motif) NEGATİF (TEMİZ)"
            resultLabel.textColor = .systemGreen
        }
    }
    
    private func appendLog(_ text: String) {
        logTextView.text += text + "\n"
        logTextView.scrollRangeToVisible(NSRange(location: logTextView.text.count - 1, length: 1))
    }
    
    private func showAlert(_ title: String, _ msg: String) {
        let a = UIAlertController(title: title, message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Tamam", style: .default))
        present(a, animated: true)
    }
}
