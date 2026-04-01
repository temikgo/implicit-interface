"String"    use
"algorithm" use
"ascii"     use
"control"   use

VowelRemover: [{
  process: [
    str:;
    String @removed set
    str.iter [
      char:;
      (
        ascii.aCode ascii.aCodeBig
        ascii.eCode ascii.eCodeBig
        ascii.iCode ascii.iCodeBig
        ascii.oCode ascii.oCodeBig
        ascii.uCode ascii.uCodeBig
        ascii.yCode ascii.yCodeBig
      ) [
        Nat8 cast char =
      ] any ~ [
        char @removed.catAsciiSymbolCode
      ] when
    ] each
    removed storageAddress String addressToReference
  ];
  setString: [@removed set];
  getString: [removed storageAddress String addressToReference];
  private removed: String;
}];
