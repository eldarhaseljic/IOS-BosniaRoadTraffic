//
//  FetchUseCasesTests.swift
//  BosniaRoadTrafficTests
//

import XCTest
@testable import Bosnia_Road_Traffic

final class FetchRadarsUseCaseTests: XCTestCase {

    private var repository: FakeRadarRepository!
    private var network: FakeNetworkMonitor!
    private var sut: FetchRadarsUseCase!

    override func setUp() {
        super.setUp()
        repository = FakeRadarRepository()
        network = FakeNetworkMonitor()
        sut = FetchRadarsUseCase(repository: repository, network: network)
    }

    func testCachedReturnsStoredRadars() async {
        repository.cached = [Fixtures.radar(id: "a")]
        let radars = await sut.cached()
        XCTAssertEqual(radars.map(\.id), ["a"])
        XCTAssertEqual(repository.refreshCallCount, 0)
    }

    func testOfflineReturnsCachedRadarsWithoutRefreshing() async {
        network.isConnected = false
        repository.cached = [Fixtures.radar(id: "cached")]

        let result = await sut()

        XCTAssertEqual(result.status, .offline)
        XCTAssertEqual(result.items.map(\.id), ["cached"])
        XCTAssertEqual(repository.refreshCallCount, 0)
    }

    func testOnlineReturnsRefreshedRadars() async {
        repository.refreshResult = .success([Fixtures.radar(id: "new1"), Fixtures.radar(id: "new2")])

        let result = await sut()

        XCTAssertEqual(result.status, .updated)
        XCTAssertEqual(result.items.map(\.id), ["new1", "new2"])
        XCTAssertEqual(repository.refreshCallCount, 1)
    }

    func testEmptyRefreshGivesEmptyStatus() async {
        repository.refreshResult = .success([])
        let result = await sut()
        XCTAssertEqual(result.status, .empty)
        XCTAssertTrue(result.items.isEmpty)
    }

    func testDomainErrorKeepsCachedRadars() async {
        repository.cached = [Fixtures.radar(id: "cached")]
        repository.refreshResult = .failure(DomainError.database)

        let result = await sut()

        XCTAssertEqual(result.status, .failed(.database))
        XCTAssertEqual(result.items.map(\.id), ["cached"])
    }

    func testUnknownErrorIsWrappedAsRemoteError() async {
        repository.refreshResult = .failure(NSError(domain: "test", code: 1,
                                                    userInfo: [NSLocalizedDescriptionKey: "Boom"]))
        let result = await sut()
        XCTAssertEqual(result.status, .failed(.remote("Boom")))
    }
}

final class FetchRoadConditionsUseCaseTests: XCTestCase {

    private var repository: FakeRoadConditionRepository!
    private var network: FakeNetworkMonitor!
    private var sut: FetchRoadConditionsUseCase!

    override func setUp() {
        super.setUp()
        repository = FakeRoadConditionRepository()
        network = FakeNetworkMonitor()
        sut = FetchRoadConditionsUseCase(repository: repository, network: network)
    }

    func testCachedReturnsStoredContent() async {
        repository.cachedConditions = [Fixtures.roadCondition(id: "a")]
        repository.cachedDetailsValue = Fixtures.roadInformation()

        let overview = await sut.cached()

        XCTAssertEqual(overview.roadConditions.items.map(\.id), ["a"])
        XCTAssertEqual(overview.details, Fixtures.roadInformation())
        XCTAssertEqual(repository.refreshConditionsCallCount, 0)
    }

    func testOfflineReturnsCachedContent() async {
        network.isConnected = false
        repository.cachedConditions = [Fixtures.roadCondition(id: "cached")]
        repository.cachedDetailsValue = Fixtures.roadInformation()

        let overview = await sut()

        XCTAssertEqual(overview.roadConditions.status, .offline)
        XCTAssertEqual(overview.roadConditions.items.map(\.id), ["cached"])
        XCTAssertEqual(overview.details, Fixtures.roadInformation())
        XCTAssertEqual(repository.refreshConditionsCallCount, 0)
        XCTAssertEqual(repository.refreshDetailsCallCount, 0)
    }

    func testOnlineRefreshesConditionsAndDetails() async {
        let newDetails = Fixtures.roadInformation(id: "new")
        repository.refreshConditionsResult = .success([Fixtures.roadCondition(id: "new")])
        repository.refreshDetailsResult = .success(newDetails)

        let overview = await sut()

        XCTAssertEqual(overview.roadConditions.status, .updated)
        XCTAssertEqual(overview.roadConditions.items.map(\.id), ["new"])
        XCTAssertEqual(overview.details, newDetails)
    }

    func testEmptyConditionsGiveEmptyStatus() async {
        repository.refreshConditionsResult = .success([])
        let overview = await sut()
        XCTAssertEqual(overview.roadConditions.status, .empty)
    }

    func testDetailsFailureIsIgnoredAndCachedDetailsAreUsed() async {
        repository.cachedDetailsValue = Fixtures.roadInformation(id: "cached")
        repository.refreshDetailsResult = .failure(TestError())
        repository.refreshConditionsResult = .success([Fixtures.roadCondition()])

        let overview = await sut()

        XCTAssertEqual(overview.roadConditions.status, .updated)
        XCTAssertEqual(overview.details?.id, "cached")
    }

    func testConditionsFailureKeepsCachedConditions() async {
        repository.cachedConditions = [Fixtures.roadCondition(id: "cached")]
        repository.refreshConditionsResult = .failure(DomainError.remote("down"))

        let overview = await sut()

        XCTAssertEqual(overview.roadConditions.status, .failed(.remote("down")))
        XCTAssertEqual(overview.roadConditions.items.map(\.id), ["cached"])
    }

    func testUnknownErrorIsWrappedAsRemoteError() async {
        repository.refreshConditionsResult = .failure(NSError(domain: "test", code: 1,
                                                              userInfo: [NSLocalizedDescriptionKey: "Boom"]))
        let overview = await sut()
        XCTAssertEqual(overview.roadConditions.status, .failed(.remote("Boom")))
    }
}
