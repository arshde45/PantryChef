//
//  TimerRingView.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Circular countdown ring drawn with Core Animation, with an animated progress stroke and a pulse effect.
//

import UIKit

class TimerRingView: UIView {

    let trackLayer = CAShapeLayer()
    let progressLayer = CAShapeLayer()
    var lineWidth : CGFloat = 14
    var currentProgress : CGFloat = 1

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    func setupLayers()
    {
        backgroundColor = UIColor.clear

        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.systemGray5.cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = (UIColor(named: "AccentColor") ?? UIColor.systemGreen).cgColor
        progressLayer.lineWidth = lineWidth
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = currentProgress

        layer.addSublayer(trackLayer)
        layer.addSublayer(progressLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let radius = (min(bounds.width, bounds.height) - lineWidth) / 2
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -CGFloat.pi / 2, endAngle: CGFloat.pi * 1.5, clockwise: true)

        trackLayer.frame = bounds
        progressLayer.frame = bounds
        trackLayer.path = path.cgPath
        progressLayer.path = path.cgPath
    }

    func setProgress(_ progress: CGFloat, animated: Bool)
    {
        let newValue = max(0, min(1, progress))
        let oldValue = progressLayer.presentation()?.strokeEnd ?? currentProgress

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        progressLayer.strokeEnd = newValue
        CATransaction.commit()

        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = oldValue
            animation.toValue = newValue
            animation.duration = 1.0
            animation.timingFunction = CAMediaTimingFunction(name: .linear)
            progressLayer.add(animation, forKey: "progress")
        } else {
            progressLayer.removeAnimation(forKey: "progress")
        }

        currentProgress = newValue
    }

    func pulse()
    {
        let pulse = CAKeyframeAnimation(keyPath: "transform.scale")
        pulse.values = [1.0, 1.12, 0.95, 1.06, 1.0]
        pulse.keyTimes = [0, 0.25, 0.5, 0.75, 1]
        pulse.duration = 0.8
        pulse.repeatCount = 2
        layer.add(pulse, forKey: "pulse")
    }
}
