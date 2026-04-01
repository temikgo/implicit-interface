"String"  use
"control" use

StringHolder: [{
  setString: [@s set];
  getString: [s storageAddress String addressToReference];
  private s: String;
}];
