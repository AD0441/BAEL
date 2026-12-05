/// Shared bounds for original data and the generated record-ID column.
public enum ProcessingLimits {
    public static let inputColumns = 128
    public static let rows = 20_000
    public static let inputPositions = 200_000
    public static let outputColumns = inputColumns + 1
    public static let outputPositions = inputPositions + rows
    public static let xmlNodes = outputPositions * 3 + rows + 1_000
}
