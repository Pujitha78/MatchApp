//
//  VenueAPIService.swift
//  MatchApp
//
//  Created by Pujitha Kadiyala on 4/10/26.
//
import Foundation
import Combine

class VenueAPIService: ObservableObject {

    // MARK: - Published State
    @Published var venues: [Venue] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - API (FULL URL)
    private let urlString =
    "https://api.foursquare.com/v2/venues/search?ll=40.7484,-73.9857&oauth_token=NPKYZ3WZ1VYMNAZ2FLX1WLECAWSMUVOQZOIDBN53F3LVZBPQ&v=20180616&limit=30"

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Fetch Venues
    func fetchVenues() {
        guard let url = URL(string: urlString) else { return }
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: FoursquareResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.venues = response.response.venues
            }
            .store(in: &cancellables)
    }
}
