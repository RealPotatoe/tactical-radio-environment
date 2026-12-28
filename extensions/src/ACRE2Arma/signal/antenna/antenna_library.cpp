#include "antenna_library.hpp"
#include "../../common/pbo/fileloader.hpp"

bool acre::signal::antenna_library::load_antenna(std::string antenna_name_, std::string antenna_path_) {
    std::lock_guard<std::mutex> lock(_library_lock);
    auto entry = _library.find(antenna_name_);
    if (entry == _library.end()) {
        acre::pbo::file_entry_p antenna_entry;
        try {
            if (acre::pbo::fileloader::get().get_file(antenna_path_, "aba", antenna_entry)) {
                const antenna_p loaded = std::make_shared<antenna>(antenna_entry->stream());
                _library[antenna_name_] = loaded;
                return true;
            }
        } catch (const std::exception &e) {
            LOG(ERROR) << "Invalid antenna file " << antenna_path_ << ": " << e.what();
        }
        return false;
    }
    return true;
};


bool acre::signal::antenna_library::get_antenna(std::string antenna_name_, antenna_p &antenna_) {
    std::lock_guard<std::mutex> lock(_library_lock);
    auto entry = _library.find(antenna_name_);
    if (entry != _library.end()) {
        antenna_ = entry->second;
        return true;
    }
    return false;
};
