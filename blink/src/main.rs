use std::collections::HashMap;

type Script = Box<dyn Fn() + Send + 'static>;

struct Dispatcher {
    registry: HashMap<String, Script>,
}
    
fn main() {
    
    let script_name: &str= "database_backup";

    let my_script = || {
        println!("Running Script...");
    };

    my_script();

}
