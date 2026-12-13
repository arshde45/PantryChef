//
//  TimerRingView.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Circular countdown ring drawn with Core Animation, with an animated progress stroke and a pulse effect.
//

import UIKit

class TimerRingView: UIView {

    // MARK: - Fields

    /// Light gray full circle drawn behind the progress.
    let trackLayer = CAShapeLayer()

    /// Green arc showing how much time is left.
    let progressLayer = CAShapeLayer()

    /// Thickness of both rings, in points.
    var lineWidth : CGFloat = 14

    /// Last progress value set, from 0 (empty) to 1 (full).
    var currentProgress : CGFloat = 1

    // MARK: - Setup

    /// Used when the view is created in code.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    /// Used when the view is loaded from the storyboard.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    /// Creates the track and progress layers and adds them to the view.
    func setupLayers()
    {
        backgroundColor = UIColor.clear

        // Clear fill, so only the outline of the circle is drawn.
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.systemGray5.cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = (UIColor(named: "AccentColor") ?? UIColor.systemGreen).cgColor
        progressLayer.lineWidth = lineWidth
        // Round ends match the Figma ring.
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = currentProgress

        // Progress is added last so it draws on top of the track.
        layer.addSublayer(trackLayer)
        layer.addSublayer(progressLayer)
    }

    /// Redraws the circle whenever the view's size changes.
    override func layoutSubviews() {
        super.layoutSubviews()

        // Subtract the line width so the stroke isn't cut off at the edges.
        let radius = (min(bounds.width, bounds.height) - lineWidth) / 2
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        // Starting at -90 degrees makes the ring begin at 12 o'clock.
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -CGFloat.pi / 2, endAngle: CGFloat.pi * 1.5, clockwise: true)

        trackLayer.frame = bounds
        progressLayer.frame = bounds
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
    }

    // MARK: - Animation

    /// Sets how full the ring is (0 to 1), optionally animating the change.
    func setProgress(_ progress: CGFloat, animated: Bool)
    {
        // Keeps the value inside 0...1 so the ring never over-draws.
        let newValue = max(0, min(1, progress))
        // Start from what is on screen right now, even mid-animation.
        let oldValue = progressLayer.presentation()?.strokeEnd ?? currentProgress

        // Turn off the layer's built-in animation so only ours runs.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        progressLayer.strokeEnd = newValue
        CATransaction.commit()

        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = oldValue
            animation.toValue = newValue
            // 1 second matches the timer tick, so the ring moves continuously.
            animation.duration = 1.0
            animation.timingFunction = CAMediaTimingFunction(name: .linear)
            progressLayer.add(animation, forKey: "progress")
        } else {
            progressLayer.removeAnimation(forKey: "progress")
        }

        currentProgress = newValue
    }

    /// Makes the ring pulse in and out when the timer finishes.
    func pulse()
    {
        let pulse = CAKeyframeAnimation(keyPath: "transform.scale")
        // Grow, shrink a little, grow, then settle back to normal size.
        pulse.values = [1.0, 1.12, 0.95, 1.06, 1.0]
        pulse.keyTimes = [0, 0.25, 0.5, 0.75, 1]
        pulse.duration = 0.8
        pulse.repeatCount = 2
        layer.add(pulse, forKey: "pulse")
    }
}
