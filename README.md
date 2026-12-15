# odinclap
![GitHub Tag](https://img.shields.io/github/v/tag/cykreet/odinclap)

This repo is setup to pull the most recent version of [`clap`](https://github.com/free-audio/clap) every week. If it's a published version newer than our latest tag, we pull the version content, generate odin bindings with [`odin-c-bindgen`](https://github.com/karl-zylinski/odin-c-bindgen) and open a pull request.

## usage

### git (submodules)

Replace `deps/clap` with the directory you'd like to place the submodule in, and replace `1.2.10` with the relevant [tag release](https://github.com/cykreet/odinclap/releases) version.

```
git submodule add git@github.com:cykreet/odinclap.git deps/clap
git -C deps/clap checkout 1.2.11
```

to change versions:

```
git -C deps/clap fetch --tags
git -C deps/clap checkout 1.2.10
```

or if you'd just prefer whatever the latest version is:

```
git submodule add git@github.com:cykreet/odinclap.git deps/clap
git submodule set-branch --branch trunk -- deps/clap
git submodule update --remote deps/clap/
```

Once you have the bindings local to your machine, you can start using it by either pointing to the relative path of the bindings directory or setup a collection and use the collection name instead. If you're using ols, [the collection would also have to be configured](https://github.com/DanielGavin/ols#configuration).

```odin
// using a directory
import clap "deps/clap"

// using a collection
import clap "deps:clap"
import "base:runtime"
import "core:c"

PluginState :: struct {
	plugin: clap.clap_plugin,
}

PLUGIN_ID		:: "com.cykreet.test"
PLUGIN_NAME		:: "Bindgen Test"
PLUGIN_VENDOR	:: "cykreet"
PLUGIN_VERSION	:: "0.0.1"

descriptor := clap.clap_plugin_descriptor {
	clap_version    = clap.CLAP_VERSION,
	id              = PLUGIN_ID,
	name            = PLUGIN_NAME,
	vendor          = PLUGIN_VENDOR,
	url             = "",
	manual_url      = "",
	support_url     = "",
	version         = PLUGIN_VERSION,
	description     = "plugin used to validate generated bindings",
	features        = raw_data([]cstring { 
		clap.CLAP_PLUGIN_FEATURE_AUDIO_EFFECT,
		clap.CLAP_PLUGIN_FEATURE_STEREO,
		nil 
	}),
}
```


## binding generation

The final bindings are generated as a result of the following process:

1. Clone clap, as previously mentioned.
2. A set of "footers" are contained in `bindings/footers` which are manually maintained files that include constants from the original header files, these aren't normally included in the bindings generated with `odin-c-bindgen`. The footer files are copied next to the source header files, `odin-c-bindgen` finds these and inserts their content near the bottom of the generated odin file.
3. We then work with 2 relevant branches: `trunk` and `clap-update/<version>`. The `trunk` branch is our point of reference for whatever the latest version is, against which new changes are compared against, and `clap-update/<version>` is the newly generated bindings branch, created on top of `trunk`. A pull request is created to merge `clap-update/<version>` into `trunk`.

From the pull request, we run build validation with the files from `test/`, and then validate the produced `clap` plugin with [`clap-validator`](https://github.com/free-audio/clap-validator). This produces a small report containing the performed test results, which can be used for review. Once merged -- we create a tagged release and do some general cleanup like removing the update branch.
