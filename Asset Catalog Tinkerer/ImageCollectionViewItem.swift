//
//  ImageCollectionViewItem.swift
//  Asset Catalog Tinkerer
//
//  Created by Guilherme Rambo on 27/03/16.
//  Copyright © 2016 Guilherme Rambo. All rights reserved.
//

import Cocoa

extension NSTextField {
    
    class func makeLabel() -> NSTextField {
        let l = NSTextField(frame: .zero)
        
        l.translatesAutoresizingMaskIntoConstraints = false
        l.isBordered = false
        l.isBezeled = false
        l.isEditable = false
        l.isSelectable = false
        l.drawsBackground = false
        l.textColor = .labelColor
        
        return l
    }
    
}

class ImageCollectionViewItem: NSCollectionViewItem {

    private struct Constants {
        static let brightImageThreshold: CGFloat = 0.55
    }
    
    var image: [String: NSObject]? {
        didSet {
            updateUI()
        }
    }
    
    fileprivate struct Colors {
        static let background = NSColor.white
        static let brightImageBackground = NSColor(calibratedWhite: 0.18, alpha: 1.0)
        static let border = NSColor(calibratedWhite: 0.9, alpha: 1.0)
        static let brightImageBorder = NSColor(calibratedWhite: 0.35, alpha: 1.0)
        static let selectedBackground = NSColor(calibratedRed: 0, green: 0.496, blue: 1, alpha: 1)
        static let selectedBorder = NSColor(calibratedRed: 0.019, green: 0.316, blue: 0.687, alpha: 1)
        static let text = NSColor(calibratedWhite: 0.18, alpha: 1.0)
        static let brightImageText = NSColor.white
        static let selectedText = NSColor.white
    }
    
    private var imageBrightness: CGFloat = 0
    
    override var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        buildUI()
        updateUI()
    }
    
    fileprivate lazy var catalogImageView: NSImageView = {
        let iv = NSImageView(frame: NSZeroRect)
        
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.imageFrameStyle = .none
        iv.imageScaling = .scaleProportionallyDown
        iv.imageAlignment = .alignCenter
        
        return iv
    }()
    
    fileprivate lazy var nameLabel: NSTextField = {
        let l = NSTextField.makeLabel()
        
        l.font = NSFont.systemFont(ofSize: 11.0, weight: .medium)
        l.textColor = Colors.text
        l.lineBreakMode = .byTruncatingMiddle
        
        return l
    }()
    
    fileprivate lazy var brightnessDebugLabel: NSTextField = {
        let l = NSTextField.makeLabel()
        
        l.font = NSFont.systemFont(ofSize: 11.0, weight: .medium)
        l.isHidden = !Preferences.shared[.debugImageBrightness]
        
        return l
    }()
    
    fileprivate func buildUI() {
        defer { installBrightnessDebugLabelIfNeeded() }
        
        guard catalogImageView.superview == nil else { return }
        
        view.wantsLayer = true
        view.layer = CALayer()
        
        catalogImageView.frame = view.bounds
        view.addSubview(catalogImageView)
        
        catalogImageView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        catalogImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        catalogImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        catalogImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        
        view.layer!.borderWidth = 1.0
        view.layer!.borderColor = Colors.border.cgColor
        view.layer!.cornerRadius = 4.0
        
        view.addSubview(nameLabel)
        nameLabel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -2.0).isActive = true
        nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        nameLabel.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 1.0, constant: -12.0).isActive = true
    }
    
    private func installBrightnessDebugLabelIfNeeded() {
        guard Preferences.shared[.debugImageBrightness], brightnessDebugLabel.superview == nil  else { return }
        
        view.addSubview(brightnessDebugLabel)
        brightnessDebugLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 2.0).isActive = true
        brightnessDebugLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4.0).isActive = true
    }
    
    fileprivate func updateUI() {
        guard isViewLoaded else { return }

        let thumbnail = image?[kACSThumbnailKey] as? NSImage
        catalogImageView.image = thumbnail
        nameLabel.stringValue = image?[kACSNameKey] as? String ?? ""
        view.toolTip = image?[kACSFilenameKey] as? String
        imageBrightness = thumbnail?.averageBrightness() ?? 0

        if Preferences.shared[.debugImageBrightness] {
            brightnessDebugLabel.stringValue = thumbnail == nil ? "" : String(format: "B: %.1f", imageBrightness)
        }

        updateAppearance()
    }

    private func updateAppearance() {
        guard isViewLoaded else { return }

        let backgroundColor: NSColor
        let borderColor: NSColor
        let textColor: NSColor
        if isSelected {
            backgroundColor = Colors.selectedBackground
            borderColor = Colors.selectedBorder
            textColor = Colors.selectedText
        } else if imageBrightness >= Constants.brightImageThreshold {
            backgroundColor = Colors.brightImageBackground
            borderColor = Colors.brightImageBorder
            textColor = Colors.brightImageText
        } else {
            backgroundColor = Colors.background
            borderColor = Colors.border
            textColor = Colors.text
        }

        view.layer?.backgroundColor = backgroundColor.cgColor
        view.layer?.borderColor = borderColor.cgColor
        nameLabel.textColor = textColor
        if Preferences.shared[.debugImageBrightness] {
            brightnessDebugLabel.textColor = textColor
        }
    }
    
}
