module example.com/blog-permalinks

go 1.26.0

// Pick ONE way to get the library (see stage 10, task 10.5):
//
// 1. From the module proxy, a tagged version (normal case):
//      go get github.com/your-user/slug@v0.1.0-rc.1
//
// 2. From source, any commit, even an untagged one; Go turns it into a
//    pseudo-version such as v0.1.0-rc.1.0.20261128162927-2726f8908b07:
//      go get github.com/your-user/slug@<commit-hash>
//
// 3. From a local checkout, with a replace directive (shown below) or with a
//    go.work workspace (go work init . ../slug).

require github.com/your-user/slug v0.1.0-rc.1

require github.com/anyascii/go v0.3.3 // indirect

replace github.com/your-user/slug => ../10-publishing
