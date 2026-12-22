//
//  extension.swift
//  Term project
//
//  Created by Stacey A on 5/23/24.
//

import UIKit

extension UIImage {
    // Downloads an image in the background, then hands it back on the main thread
    static func load(from url: URL, completion: @escaping (UIImage) -> Void) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                completion(image)
            }
        }.resume()
    }
}

